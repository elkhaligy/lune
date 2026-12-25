import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/lyrics.dart';
import '../../domain/track.dart';
import '../../services/lyrics_loader.dart';
import '../../services/ports.dart';
import 'lyrics_event.dart';
import 'lyrics_state.dart';

/// Keeps the lyrics and the current line matched to the song that is playing.
class LyricsBloc extends Bloc<LyricsEvent, LyricsState> {
  LyricsBloc(this._player, this._loader)
    : super(const LyricsState(LyricsStatus.playerClosed)) {
    on<TrackChanged>(_handleTrack);
    on<LyricsUpdated>(_handleUpdate);
    on<PositionMoved>(_handlePosition);
    on<LineSelected>((event, emit) => _playLine(event.index, emit));
    on<LineStepped>(
      (event, emit) =>
          _playLine((state.currentLineIndex ?? 0) + event.offset, emit),
    );
    on<LoopToggled>((event, emit) => emit(_copy(isLooping: !state.isLooping)));
    on<TranslationToggled>(
      (event, emit) => emit(_copy(showsTranslation: !state.showsTranslation)),
    );
    on<RetryRequested>((event, emit) => _load());
    _playerSubscription = _player.changes.listen(
      (_) => add(const TrackChanged()),
    );
    add(const TrackChanged());
  }

  final MusicPlayer _player;
  final LyricsLoader _loader;
  late final StreamSubscription<void> _playerSubscription;
  StreamSubscription<LoadingUpdate>? _loading;
  Track? _track;

  void _handleTrack(TrackChanged event, Emitter<LyricsState> emit) {
    final track = _player.currentTrack;
    if (track != null && track.id == _track?.id) return;
    _track = track;
    if (track != null && !track.isAdvertisement) {
      // The previous state stays until the first update, so stored songs don't flicker.
      _load();
      return;
    }
    _loading?.cancel();
    emit(
      _withStatus(
        !_player.isRunning
            ? LyricsStatus.playerClosed
            : track == null
            ? LyricsStatus.nothingPlaying
            : LyricsStatus.advertisement,
      ),
    );
  }

  void _load() {
    final track = _track;
    if (track == null) return;
    // Cancelling drops the updates of the song before.
    _loading?.cancel();
    _loading = _loader
        .load(track)
        .listen((update) => add(LyricsUpdated(track.id, update)));
  }

  void _handleUpdate(LyricsUpdated event, Emitter<LyricsState> emit) {
    if (event.trackId != _track?.id) return;
    final lyrics = event.update.lyrics;
    switch (event.update.step) {
      case LoadingStep.searching:
        emit(_withStatus(LyricsStatus.searching));
      case LoadingStep.notFound:
        emit(_withStatus(LyricsStatus.notFound));
      case LoadingStep.libraryUnavailable:
        emit(_withStatus(LyricsStatus.libraryUnavailable));
      case LoadingStep.found:
      case LoadingStep.translated:
      case LoadingStep.translationFailed:
        emit(
          LyricsState(
            LyricsStatus.ready,
            lyrics: lyrics,
            currentLineIndex: lyrics!.lineIndexAt(_player.positionSeconds),
            hasTranslationFailed:
                event.update.step == LoadingStep.translationFailed,
            isLooping: state.isLooping,
            showsTranslation: state.showsTranslation,
          ),
        );
    }
  }

  void _handlePosition(PositionMoved event, Emitter<LyricsState> emit) {
    final lyrics = state.lyrics;
    final current = state.currentLineIndex;
    if (lyrics == null) return;
    final position = _player.positionSeconds;
    if (state.isLooping && current != null && _player.isPlaying) {
      final end = lyrics.lineEndSeconds(current, _track?.durationSeconds ?? 0);
      final start = lyrics.lines[current].startSeconds!;
      // Just past the end is the line finishing. Further away is the user seeking.
      if (end != null && position >= end && position < end + 1) {
        _player.playFrom(start);
        return;
      }
    }
    emit(_copy(currentLineIndex: lyrics.lineIndexAt(position)));
  }

  void _playLine(int index, Emitter<LyricsState> emit) {
    final Lyrics? lyrics = state.lyrics;
    if (lyrics == null || !lyrics.isTimed) return;
    final line = index.clamp(0, lyrics.lines.length - 1);
    emit(_copy(currentLineIndex: line));
    _player.playFrom(lyrics.lines[line].startSeconds!);
  }

  LyricsState _withStatus(LyricsStatus status) => LyricsState(
    status,
    isLooping: state.isLooping,
    showsTranslation: state.showsTranslation,
  );

  LyricsState _copy({
    int? currentLineIndex = -1,
    bool? isLooping,
    bool? showsTranslation,
  }) => LyricsState(
    state.status,
    lyrics: state.lyrics,
    currentLineIndex: currentLineIndex == -1
        ? state.currentLineIndex
        : currentLineIndex,
    hasTranslationFailed: state.hasTranslationFailed,
    isLooping: isLooping ?? state.isLooping,
    showsTranslation: showsTranslation ?? state.showsTranslation,
  );

  @override
  Future<void> close() async {
    await _playerSubscription.cancel();
    await _loading?.cancel();
    return super.close();
  }
}
