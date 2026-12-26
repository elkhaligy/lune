import 'dart:async';
import 'dart:typed_data';

import 'package:dbus/dbus.dart';

import 'package:lune/repositories/playback_clock.dart';
import 'package:lune/repositories/player_repository.dart';
import 'package:lune/repositories/responses/player_track_response.dart';

// MPRIS is the standard way for Linux apps to see and control a media player.
const _busName = 'org.mpris.MediaPlayer2.spotify';
const _playerInterface = 'org.mpris.MediaPlayer2.Player';
const _microseconds = 1000000;

/// PlayerRepository backed by the Spotify desktop app on Linux.
class MprisPlayerRepository implements PlayerRepository {
  MprisPlayerRepository({DBusClient? client})
    : _client = client ?? DBusClient.session() {
    _spotify = DBusRemoteObject(
      _client,
      name: _busName,
      path: DBusObjectPath('/org/mpris/MediaPlayer2'),
    );
    _subscriptions = [
      _client.nameOwnerChanged
          .where((event) => event.name == _busName)
          .listen((_) => _read()),
      _spotify.propertiesChanged.listen((_) => _read()),
      DBusRemoteObjectSignalStream(
        object: _spotify,
        interface: _playerInterface,
        name: 'Seeked',
      ).listen((signal) {
        _ignorePendingPositions();
        _clock.setPosition(signal.values.first.asInt64() / _microseconds);
        _changes.add(null);
      }),
    ];
    // Spotify does not announce its position while playing, so it has to be asked.
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _readPosition());
    _read();
  }

  final DBusClient _client;
  late final DBusRemoteObject _spotify;
  late final List<StreamSubscription<Object?>> _subscriptions;
  late final Timer _timer;
  final _clock = PlaybackClock();
  final _changes = StreamController<void>.broadcast();
  int _latestPositionRequest = 0;
  int _latestRead = 0;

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
  Future<Uint8List?> readCover(String coverUrl) async => null;
  @override
  void togglePlayback() {
    if (!isRunning) return;
    // Spotify reports a pause a quarter of a second late, so take it as done.
    // Its report, or a failure, puts this right if it was not.
    _latestRead++; // answers on their way describe the state before
    isPlaying = !isPlaying;
    _clock.setRunning(isPlaying);
    _changes.add(null);
    _send('PlayPause');
  }

  @override
  void nextTrack() => _send('Next');

  @override
  void previousTrack() => _send('Previous');

  @override
  void playFrom(double positionSeconds) {
    final track = currentTrack;
    if (track == null) return;
    _ignorePendingPositions();
    _clock.setPosition(positionSeconds);
    _send('SetPosition', [
      DBusObjectPath(track.id),
      DBusInt64((positionSeconds * _microseconds).round()),
    ]);
    if (!isPlaying) _send('Play');
    _changes.add(null);
  }

  @override
  void setVolume(double newVolume) {
    if (!isRunning) return;
    volume = newVolume;
    _sendVolume(newVolume);
    _changes.add(null);
  }

  Future<void> _sendVolume(double newVolume) async {
    try {
      await _spotify.setProperty(
        _playerInterface,
        'Volume',
        DBusDouble(newVolume),
      );
    } on DBusMethodResponseException {
      // the next read shows what Spotify really does
    }
  }

  Future<void> dispose() async {
    _timer.cancel();
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _changes.close();
    await _client.close();
  }

  Future<void> _send(String method, [List<DBusValue> values = const []]) async {
    if (!isRunning) return;
    try {
      await _spotify.callMethod(_playerInterface, method, values);
    } on DBusMethodResponseException {
      await _read(); // back to what Spotify really does
    }
  }

  Future<void> _read() async {
    final request = ++_latestRead;
    Map<String, DBusValue>? properties;
    try {
      properties = await _spotify.getAllProperties(_playerInterface);
    } on DBusMethodResponseException {
      properties = null; // Spotify is closed
    }
    if (request != _latestRead || _changes.isClosed) return;
    final previousId = currentTrack?.id;
    isRunning = properties != null && properties.isNotEmpty;
    final metadata = properties?['Metadata'];
    currentTrack = metadata == null
        ? null
        : trackFromMetadata(metadata.asStringVariantDict());
    isPlaying = properties?['PlaybackStatus']?.asString() == 'Playing';
    volume = properties?['Volume']?.asDouble() ?? volume;
    _clock.setRunning(isPlaying);
    if (currentTrack?.id != previousId) _clock.setPosition(0);
    _changes.add(null);
    await _readPosition();
  }

  Future<void> _readPosition() async {
    if (!isRunning) return;
    final request = ++_latestPositionRequest;
    try {
      final value = await _spotify.getProperty(_playerInterface, 'Position');
      if (request == _latestPositionRequest) {
        _clock.correct(value.asInt64() / _microseconds);
      }
    } on DBusMethodResponseException {
      // the next request will correct the clock
    }
  }

  /// Answers already on their way describe the position before a jump.
  void _ignorePendingPositions() => _latestPositionRequest++;
}

PlayerTrackResponse? trackFromMetadata(Map<String, DBusValue> metadata) {
  Object? value(String key) => metadata[key]?.toNative();
  final id = value('mpris:trackid')?.toString();
  if (id == null || id.isEmpty) return null;
  final artists = value('xesam:artist');
  final length = value('mpris:length');
  return PlayerTrackResponse(
    id: id,
    title: value('xesam:title') as String? ?? '',
    artist: artists is Iterable && artists.isNotEmpty ? '${artists.first}' : '',
    album: value('xesam:album') as String? ?? '',
    durationSeconds: length is num ? length / _microseconds : 0,
    isAdvertisement: id.contains('/ad/'),
    coverUrl: value('mpris:artUrl') as String? ?? '',
  );
}
