import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/ports.dart';
import 'playback_event.dart';
import 'playback_state.dart';

/// Keeps the song, its cover and its position as the player has them.
class PlaybackBloc extends Bloc<PlaybackEvent, PlaybackState> {
  PlaybackBloc(this._player, this._covers) : super(const PlaybackState()) {
    on<PlayerChanged>(_handlePlayerChanged);
    on<PositionTicked>((event, emit) => emit(_read(state.cover)));
    on<PlaybackToggled>((event, emit) => _player.togglePlayback());
    on<TrackSkipped>(
      (event, emit) =>
          event.isForward ? _player.nextTrack() : _player.previousTrack(),
    );
    on<PositionSelected>((event, emit) {
      _player.playFrom(event.positionSeconds);
      emit(_read(state.cover));
    });
    on<CoverLoaded>((event, emit) {
      if (event.coverUrl == _coverUrl) emit(_read(event.cover));
    });
    _subscription = _player.changes.listen((_) => add(const PlayerChanged()));
    add(const PlayerChanged());
  }

  final MusicPlayer _player;
  final CoverLibrary _covers;
  late final StreamSubscription<void> _subscription;
  String _coverUrl = '';

  void _handlePlayerChanged(PlayerChanged event, Emitter<PlaybackState> emit) {
    final url = _player.currentTrack?.coverUrl ?? '';
    final isNewCover = url != _coverUrl;
    _coverUrl = url;
    // The old cover stays until the new one arrives, so the background never flashes.
    emit(_read(url.isEmpty ? null : state.cover));
    if (isNewCover && url.isNotEmpty) _loadCover(url);
  }

  Future<void> _loadCover(String url) async {
    try {
      final cover = await _covers.load(url);
      if (!isClosed) add(CoverLoaded(url, cover));
    } on ServiceUnavailable {
      // a missing cover is not worth an error message
      if (!isClosed) add(CoverLoaded(url, null));
    }
  }

  PlaybackState _read(Uint8List? cover) => PlaybackState(
    track: _player.currentTrack,
    isPlaying: _player.isPlaying,
    positionSeconds: _player.positionSeconds,
    cover: cover,
  );

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
