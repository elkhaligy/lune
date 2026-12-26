import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';

import 'package:lune/repositories/playback_clock.dart';
import 'package:lune/repositories/player_repository.dart';
import 'package:lune/repositories/responses/player_track_response.dart';
import 'package:lune/repositories/responses/smtc_state_response.dart';

const _channelName = 'lune/spotify';
const _pollInterval = Duration(milliseconds: 250);
// Windows reports a change a moment late, so what was just asked is taken as
// done for this long.
const _commandSettleTime = Duration(seconds: 1);
// A new song's title and length don't arrive together.
const _readsToAcceptTrack = 3;
// Smaller differences are the clock being eased, not a jump.
const _jumpSeconds = .5;
const _advertisementTitles = {'Advertisement', 'Spotify'};

/// PlayerRepository backed by the Spotify desktop app on Windows, through the
/// system media controls (SMTC). `windows/runner/spotify_bridge.cpp` is the
/// other end.
class SmtcPlayerRepository implements PlayerRepository {
  /// Tests pass no [pollInterval] and call [refresh] themselves.
  SmtcPlayerRepository({
    this._channel = const MethodChannel(_channelName),
    Duration? pollInterval = _pollInterval,
    Duration Function()? elapsed,
  }) : _elapsed = elapsed ?? _startStopwatch() {
    if (pollInterval != null) {
      _timer = Timer.periodic(pollInterval, (_) => refresh());
    }
  }

  static Duration Function() _startStopwatch() {
    final watch = Stopwatch()..start();
    return () => watch.elapsed;
  }

  final MethodChannel _channel;
  final Duration Function() _elapsed;
  Timer? _timer;
  final _clock = PlaybackClock();
  final _changes = StreamController<void>.broadcast();

  Duration _settledAt = Duration.zero;
  bool _isReading = false;
  int? _reportStamp;
  PlayerTrackResponse? _nextTrack;
  int _nextTrackReads = 0;
  int _coverVersion = 0;
  String _coverUrl = '';
  Uint8List? _cover;

  @override
  bool isRunning = false;
  @override
  bool isPlaying = false;
  @override
  PlayerTrackResponse? currentTrack;
  @override
  double volume = 0;
  @override
  double get positionSeconds => _clock.positionSeconds;
  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<Uint8List?> readCover(String coverUrl) async =>
      coverUrl == _coverUrl ? _cover : null;

  @override
  void togglePlayback() {
    if (!isRunning) return;
    isPlaying = !isPlaying;
    _clock.setRunning(isPlaying);
    _sendAndSettle('toggle');
    _changes.add(null);
  }

  @override
  void nextTrack() => _send('next');

  @override
  void previousTrack() => _send('previous');

  @override
  void playFrom(double positionSeconds) {
    if (currentTrack == null) return;
    _clock.setPosition(positionSeconds);
    _sendAndSettle('seek', positionSeconds);
    if (!isPlaying) {
      isPlaying = true;
      _clock.setRunning(true);
      _send('play');
    }
    _changes.add(null);
  }

  @override
  void setVolume(double newVolume) {
    if (!isRunning) return;
    volume = newVolume;
    _sendAndSettle('volume', newVolume);
    _changes.add(null);
  }

  Future<void> dispose() async {
    _timer?.cancel();
    await _changes.close();
  }

  /// Reads what Spotify is doing and takes in what is new.
  Future<void> refresh() async {
    if (_isReading) return;
    _isReading = true;
    try {
      final map = await _channel.invokeMapMethod<String, Object?>('read');
      if (map == null) {
        _forgetPlayer();
      } else {
        await _takeIn(SmtcStateResponse.fromMap(map));
      }
    } finally {
      _isReading = false;
    }
  }

  void _forgetPlayer() {
    if (!isRunning) return;
    isRunning = false;
    isPlaying = false;
    currentTrack = null;
    _nextTrack = null;
    _clock.setRunning(false);
    _clock.setPosition(0);
    _changes.add(null);
  }

  Future<void> _takeIn(SmtcStateResponse state) async {
    var hasChanged = !isRunning;
    isRunning = true;
    if (state.coverVersion != _coverVersion) await _takeCover(state);

    final isSettled = _elapsed() >= _settledAt;
    if (isSettled) {
      hasChanged |= isPlaying != state.isPlaying;
      isPlaying = state.isPlaying;
      _clock.setRunning(isPlaying);
      final newVolume = state.volume ?? volume;
      hasChanged |= newVolume != volume;
      volume = newVolume;
    }

    final track = _trackFrom(state);
    if (track == null) {
      hasChanged |= currentTrack != null;
      currentTrack = null;
    } else if (_isSameSong(track, currentTrack)) {
      _nextTrack = null;
      hasChanged |= track.coverUrl != currentTrack!.coverUrl;
      currentTrack = track;
    } else {
      _nextTrackReads = _isSameSong(track, _nextTrack)
          ? _nextTrackReads + 1
          : 1;
      _nextTrack = track;
      // Its position would be read against the song still shown.
      if (_nextTrackReads < _readsToAcceptTrack) return _announce(hasChanged);
      currentTrack = track;
      _nextTrack = null;
      _clock.setPosition(0);
      _reportStamp = null;
      hasChanged = true;
    }

    // Only a new report says anything the clock does not know already, and an
    // old one would add the time spent paused.
    if (isSettled && state.reportStamp != _reportStamp) {
      _reportStamp = state.reportStamp;
      final before = positionSeconds;
      _clock.correct(
        state.positionSeconds +
            (state.isPlaying ? state.positionAgeSeconds : 0),
      );
      hasChanged |= (positionSeconds - before).abs() > _jumpSeconds;
    }
    _announce(hasChanged);
  }

  void _announce(bool hasChanged) {
    if (hasChanged && !_changes.isClosed) _changes.add(null);
  }

  Future<void> _takeCover(SmtcStateResponse state) async {
    _coverVersion = state.coverVersion;
    _cover = await _channel.invokeMethod<Uint8List>('cover');
    final cover = _cover;
    _coverUrl = cover == null || cover.isEmpty
        ? ''
        : '$playerCoverPrefix${sha256.convert(cover)}';
  }

  bool _isSameSong(PlayerTrackResponse track, PlayerTrackResponse? other) =>
      track.id == other?.id && track.durationSeconds == other?.durationSeconds;

  PlayerTrackResponse? _trackFrom(SmtcStateResponse state) {
    if (state.title.isEmpty) return null;
    // Windows gives no id. The hash keeps names in any alphabet apart in the
    // saved lyrics' file names.
    final names = '${state.title}\n${state.artist}\n${state.album}';
    return PlayerTrackResponse(
      id: 'windows_${sha256.convert(utf8.encode(names))}',
      title: state.title,
      artist: state.artist,
      album: state.album,
      durationSeconds: state.durationSeconds,
      isAdvertisement:
          state.album.isEmpty && _advertisementTitles.contains(state.title),
      coverUrl: _coverUrl,
    );
  }

  void _sendAndSettle(String method, [double? value]) {
    _settledAt = _elapsed() + _commandSettleTime;
    _send(method, value);
  }

  void _send(String method, [double? value]) {
    if (isRunning) unawaited(_channel.invokeMethod<void>(method, value));
  }
}
