import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paroles/core/logging.dart';
import 'package:paroles/core/result.dart';
import 'package:paroles/services/cover_service.dart';
import 'package:paroles/services/playback_service.dart';
import 'package:paroles/ui/pages/player_screen/blocs/playback/playback_event.dart';
import 'package:paroles/ui/pages/player_screen/blocs/playback/playback_state.dart';

/// The song, its cover and its position as the player has them.
class PlaybackBloc extends Bloc<PlaybackEvent, PlaybackState> {
  PlaybackBloc({required this._playbackService, required this._coverService})
    : super(const PlaybackState()) {
    on<PlaybackPlayerChanged>(_onPlayerChanged);
    on<PlaybackCoverRequested>(_onCoverRequested, transformer: restartable());
    on<PlaybackPositionTicked>(_onPositionTicked);
    on<PlaybackToggled>(_onToggled);
    on<PlaybackTrackSkipped>(_onTrackSkipped);
    on<PlaybackPositionSelected>(_onPositionSelected);
    on<PlaybackVolumeChanged>(_onVolumeChanged);
    _playerSubscription = _playbackService.changes.listen(
      (_) => add(const PlaybackPlayerChanged()),
    );
    add(const PlaybackPlayerChanged());
  }

  final PlaybackService _playbackService;
  final CoverService _coverService;
  late final StreamSubscription<void> _playerSubscription;

  void _onPlayerChanged(
    PlaybackPlayerChanged event,
    Emitter<PlaybackState> emit,
  ) {
    final playback = _playbackService.buildPlayback();
    final coverUrl = playback.track?.coverUrl ?? '';
    final isNewCover = coverUrl != state.screenData.coverUrl;
    emit(
      state.copyWith(
        // The old cover stays until the new one arrives: no flash.
        screenData: state.screenData.copyWith(
          track: () => playback.track,
          coverUrl: coverUrl,
          cover: coverUrl.isEmpty ? () => null : null,
        ),
        uiState: state.uiState.copyWith(
          isPlaying: playback.isPlaying,
          positionSeconds: playback.positionSeconds,
          volume: playback.volume,
        ),
      ),
    );
    if (isNewCover && coverUrl.isNotEmpty) {
      add(PlaybackCoverRequested(coverUrl));
    }
  }

  Future<void> _onCoverRequested(
    PlaybackCoverRequested event,
    Emitter<PlaybackState> emit,
  ) async {
    final coverResult = await _coverService.loadCover(event.coverUrl);
    final cover = switch (coverResult) {
      Success(:final data) => data,
      Failure() => null,
    };
    // A missing cover is not worth an error message.
    if (coverResult case Failure(:final failure)) {
      logWarning('Cover not loaded: $failure');
    }
    emit(
      state.copyWith(screenData: state.screenData.copyWith(cover: () => cover)),
    );
  }

  void _onPositionTicked(
    PlaybackPositionTicked event,
    Emitter<PlaybackState> emit,
  ) => _emitPosition(emit);

  void _onToggled(PlaybackToggled event, Emitter<PlaybackState> emit) =>
      _playbackService.togglePlayback();

  void _onTrackSkipped(
    PlaybackTrackSkipped event,
    Emitter<PlaybackState> emit,
  ) => event.isForward
      ? _playbackService.skipToNext()
      : _playbackService.skipToPrevious();

  void _onPositionSelected(
    PlaybackPositionSelected event,
    Emitter<PlaybackState> emit,
  ) {
    _playbackService.playFrom(event.positionSeconds);
    _emitPosition(emit);
  }

  void _onVolumeChanged(
    PlaybackVolumeChanged event,
    Emitter<PlaybackState> emit,
  ) {
    _playbackService.changeVolume(event.change);
    emit(
      state.copyWith(
        uiState: state.uiState.copyWith(
          volume: _playbackService.buildPlayback().volume,
        ),
      ),
    );
  }

  void _emitPosition(Emitter<PlaybackState> emit) => emit(
    state.copyWith(
      uiState: state.uiState.copyWith(
        positionSeconds: _playbackService.buildPlayback().positionSeconds,
      ),
    ),
  );

  @override
  Future<void> close() async {
    await _playerSubscription.cancel();
    return super.close();
  }
}
