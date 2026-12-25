import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paroles/core/logging.dart';
import 'package:paroles/core/result.dart';
import 'package:paroles/services/lyrics_service.dart';
import 'package:paroles/services/playback_service.dart';
import 'package:paroles/services/singing_service.dart';
import 'package:paroles/services/thin_models/lyrics_thin_model.dart';
import 'package:paroles/services/thin_models/singing_thin_model.dart';
import 'package:paroles/services/thin_models/song_thin_model.dart';
import 'package:paroles/services/thin_models/track_thin_model.dart';
import 'package:paroles/ui/pages/player_screen/blocs/lyrics/lyrics_event.dart';
import 'package:paroles/ui/pages/player_screen/blocs/lyrics/lyrics_load_status.dart';
import 'package:paroles/ui/pages/player_screen/blocs/lyrics/lyrics_screen_data.dart';
import 'package:paroles/ui/pages/player_screen/blocs/lyrics/lyrics_state.dart';

/// The lyrics of the song that is on, and where the singer is in them.
class LyricsBloc extends Bloc<LyricsEvent, LyricsState> {
  LyricsBloc({
    required this._playbackService,
    required this._lyricsService,
    required this._singingService,
  }) : super(const LyricsState()) {
    on<LyricsLoadRequested>(_onLoadRequested, transformer: restartable());
    on<LyricsPositionTicked>(_onPositionTicked);
    on<LyricsGlowTicked>(_onGlowTicked);
    on<LyricsLineSelected>(_onLineSelected);
    on<LyricsLineStepped>(_onLineStepped);
    on<LyricsLoopToggled>(_onLoopToggled);
    on<LyricsTranslationToggled>(_onTranslationToggled);
    _songSubscription = _playbackService.songChanges.listen(
      (_) => add(const LyricsSongChanged()),
    );
    add(const LyricsSongChanged());
  }

  final PlaybackService _playbackService;
  final LyricsService _lyricsService;
  final SingingService _singingService;
  late final StreamSubscription<SongThinModel> _songSubscription;

  Future<void> _onLoadRequested(
    LyricsLoadRequested event,
    Emitter<LyricsState> emit,
  ) async {
    final song = _playbackService.buildSong();
    final track = song.track;
    if (track == null || track.isAdvertisement) {
      _emitWithoutSong(emit, _statusWithoutSong(song));
      return;
    }
    final storedLyrics = await _lyricsService.loadStoredLyrics(track);
    if (emit.isDone) return;
    if (storedLyrics != null) {
      _emitLyrics(emit, storedLyrics);
      if (!storedLyrics.isTranslated) {
        await _translate(emit, track, storedLyrics);
      }
      return;
    }
    _emitWithoutSong(emit, LyricsLoadStatus.loading);
    final findResult = await _lyricsService.findLyrics(track);
    if (emit.isDone) return;
    switch (findResult) {
      case Success(:final data):
        _emitLyrics(emit, data);
        await _translate(emit, track, data);
      case Failure(:final failure):
        logWarning('Lyrics not found: $failure');
        _emitWithoutSong(emit, LyricsLoadStatus.failure);
        emit(
          state.copyWith(
            uiState: state.uiState.copyWith(loadError: () => failure),
          ),
        );
    }
  }

  Future<void> _translate(
    Emitter<LyricsState> emit,
    TrackThinModel track,
    LyricsThinModel lyrics,
  ) async {
    final translateResult = await _lyricsService.translateLyrics(track, lyrics);
    if (emit.isDone) return;
    switch (translateResult) {
      case Success(:final data):
        emit(
          state.copyWith(
            screenData: LyricsScreenData(
              lyrics: data,
              secondsPerSyllable: state.screenData.secondsPerSyllable,
              isWordTimed: state.screenData.isWordTimed,
            ),
          ),
        );
      case Failure(:final failure):
        logWarning('Lyrics not translated: $failure');
        emit(
          state.copyWith(
            uiState: state.uiState.copyWith(translationError: () => failure),
          ),
        );
    }
  }

  void _onPositionTicked(
    LyricsPositionTicked event,
    Emitter<LyricsState> emit,
  ) => _emitSinging(emit);

  void _onGlowTicked(LyricsGlowTicked event, Emitter<LyricsState> emit) {
    final singing = _buildSinging();
    // Moving to another line is the slower tick's job.
    if (singing == null ||
        singing.lineIndex != state.uiState.currentLineIndex) {
      return;
    }
    emit(
      state.copyWith(
        uiState: state.uiState.copyWith(sungShare: singing.sungShare),
      ),
    );
  }

  void _onLineSelected(LyricsLineSelected event, Emitter<LyricsState> emit) =>
      _playLine(emit, event.lineIndex);

  void _onLineStepped(LyricsLineStepped event, Emitter<LyricsState> emit) =>
      _playLine(emit, (state.uiState.currentLineIndex ?? 0) + event.offset);

  void _onLoopToggled(LyricsLoopToggled event, Emitter<LyricsState> emit) =>
      emit(
        state.copyWith(
          formInput: state.formInput.copyWith(
            isLooping: !state.formInput.isLooping,
          ),
        ),
      );

  void _onTranslationToggled(
    LyricsTranslationToggled event,
    Emitter<LyricsState> emit,
  ) => emit(
    state.copyWith(
      formInput: state.formInput.copyWith(
        showsTranslation: !state.formInput.showsTranslation,
      ),
    ),
  );

  void _playLine(Emitter<LyricsState> emit, int lineIndex) {
    final lyrics = state.screenData.lyrics;
    if (lyrics == null || !lyrics.isTimed) return;
    final index = lineIndex.clamp(0, lyrics.lines.length - 1);
    emit(
      state.copyWith(
        uiState: state.uiState.copyWith(
          currentLineIndex: () => index,
          sungShare: 0,
        ),
      ),
    );
    _playbackService.playFrom(lyrics.lines[index].startSeconds!);
  }

  SingingThinModel? _buildSinging() {
    final lyrics = state.screenData.lyrics;
    if (lyrics == null) return null;
    final playback = _playbackService.buildPlayback();
    return _singingService.buildSinging(
      lyrics,
      positionSeconds: playback.positionSeconds,
      songDurationSeconds: playback.track?.durationSeconds ?? 0,
      secondsPerSyllable: state.screenData.secondsPerSyllable,
      loopedLineIndex: state.formInput.isLooping && playback.isPlaying
          ? state.uiState.currentLineIndex
          : null,
    );
  }

  void _emitSinging(Emitter<LyricsState> emit) {
    final singing = _buildSinging();
    if (singing == null) return;
    emit(
      state.copyWith(
        uiState: state.uiState.copyWith(
          currentLineIndex: () => singing.lineIndex,
          sungShare: singing.sungShare,
        ),
      ),
    );
    final repeatFromSeconds = singing.repeatFromSeconds;
    if (repeatFromSeconds != null) {
      _playbackService.playFrom(repeatFromSeconds);
    }
  }

  void _emitLyrics(Emitter<LyricsState> emit, LyricsThinModel lyrics) {
    emit(
      LyricsState(
        formInput: state.formInput,
        screenData: LyricsScreenData(
          lyrics: lyrics,
          secondsPerSyllable: _singingService.buildSecondsPerSyllable(lyrics),
          isWordTimed: _singingService.isWordTimed(lyrics),
        ),
        uiState: state.uiState.copyWith(
          loadStatus: LyricsLoadStatus.success,
          loadError: () => null,
          translationError: () => null,
          currentLineIndex: () => null,
          sungShare: 0,
        ),
      ),
    );
    _emitSinging(emit);
  }

  void _emitWithoutSong(Emitter<LyricsState> emit, LyricsLoadStatus status) =>
      emit(
        LyricsState(
          formInput: state.formInput,
          uiState: state.uiState.copyWith(
            loadStatus: status,
            loadError: () => null,
            translationError: () => null,
            currentLineIndex: () => null,
            sungShare: 0,
          ),
        ),
      );

  LyricsLoadStatus _statusWithoutSong(SongThinModel song) =>
      !song.isPlayerRunning
      ? LyricsLoadStatus.playerClosed
      : song.track == null
      ? LyricsLoadStatus.nothingPlaying
      : LyricsLoadStatus.advertisement;

  @override
  Future<void> close() async {
    await _songSubscription.cancel();
    return super.close();
  }
}
