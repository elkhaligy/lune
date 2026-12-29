import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lune/core/logging.dart';
import 'package:lune/core/result.dart';
import 'package:lune/services/playback_service.dart';
import 'package:lune/services/thin_models/saved_word_thin_model.dart';
import 'package:lune/services/thin_models/song_thin_model.dart';
import 'package:lune/services/word_service.dart';
import 'package:lune/ui/pages/player_screen/blocs/words/words_event.dart';
import 'package:lune/ui/pages/player_screen/blocs/words/words_form_input.dart';
import 'package:lune/ui/pages/player_screen/blocs/words/words_state.dart';
import 'package:lune/ui/pages/player_screen/blocs/words/words_ui_state.dart';

/// The word being looked at, and the words the reader has saved.
class WordsBloc extends Bloc<WordsEvent, WordsState> {
  WordsBloc({required this._wordService, required this._playbackService})
    : super(const WordsState()) {
    on<WordsStarted>(_onStarted);
    on<WordsWordTapped>(_onWordTapped, transformer: restartable());
    on<WordsSaveToggled>(_onSaveToggled);
    on<WordsWordForgotten>(_onWordForgotten);
    on<WordsExportRequested>(_onExportRequested);
    on<WordsLookupClosed>(_onLookupClosed);
    on<WordsSongChanged>(_onSongChanged);
    on<WordsLineSelected>(_onLineSelected);
    _songSubscription = _playbackService.songChanges.listen(
      (_) => add(const WordsSongChanged()),
    );
    add(const WordsStarted());
  }

  final WordService _wordService;
  final PlaybackService _playbackService;
  late final StreamSubscription<SongThinModel> _songSubscription;

  Future<void> _onStarted(WordsStarted event, Emitter<WordsState> emit) async {
    final savedWords = await _wordService.loadSavedWords();
    emit(
      state.copyWith(
        screenData: state.screenData.copyWith(savedWords: savedWords),
      ),
    );
  }

  Future<void> _onWordTapped(
    WordsWordTapped event,
    Emitter<WordsState> emit,
  ) async {
    final word = _wordService.buildWord(event.token);
    if (word.isEmpty) return;
    // Only the first word pauses: the song is already held for the next.
    final shouldResume =
        state.uiState.shouldResume ||
        (event.pausesSong && _playbackService.pause());
    final saved = state.screenData.savedWords
        .where((each) => each.word == word)
        .firstOrNull;
    emit(
      state.copyWith(
        screenData: state.screenData.copyWith(meaning: () => saved?.meaning),
        formInput: WordsFormInput(
          word: word,
          line: event.line,
          song: _playbackService.buildSong().track?.title ?? '',
          language: event.language,
        ),
        uiState: WordsUiState(shouldResume: shouldResume),
      ),
    );
    if (saved != null) return;
    final lookUpResult = await _wordService.lookUpWord(
      word,
      sourceLanguage: event.language,
    );
    // Closed, or another word, while we waited.
    if (emit.isDone || state.formInput.word != word) return;
    switch (lookUpResult) {
      case Success(:final data):
        emit(
          state.copyWith(
            screenData: state.screenData.copyWith(meaning: () => data),
          ),
        );
      case Failure(:final failure):
        logWarning('Word not looked up: $failure');
        emit(
          state.copyWith(uiState: state.uiState.copyWith(error: () => failure)),
        );
    }
  }

  Future<void> _onSaveToggled(
    WordsSaveToggled event,
    Emitter<WordsState> emit,
  ) async {
    final word = state.formInput.word;
    final meaning = state.screenData.meaning;
    if (word == null || meaning == null) return;
    final savedWords = await _wordService.toggleSavedWord(
      SavedWordThinModel(
        word,
        meaning,
        line: state.formInput.line,
        song: state.formInput.song,
      ),
    );
    emit(
      state.copyWith(
        screenData: state.screenData.copyWith(savedWords: savedWords),
      ),
    );
  }

  Future<void> _onWordForgotten(
    WordsWordForgotten event,
    Emitter<WordsState> emit,
  ) async {
    final savedWords = await _wordService.forgetWord(event.word);
    emit(
      state.copyWith(
        screenData: state.screenData.copyWith(savedWords: savedWords),
        uiState: state.uiState.copyWith(exportedPath: () => null),
      ),
    );
  }

  Future<void> _onExportRequested(
    WordsExportRequested event,
    Emitter<WordsState> emit,
  ) async {
    final exportResult = await _wordService.exportWords(
      state.screenData.savedWords,
    );
    switch (exportResult) {
      case Success(:final data):
        emit(
          state.copyWith(
            uiState: state.uiState.copyWith(
              exportedPath: () => data,
              exportError: () => null,
            ),
          ),
        );
      case Failure(:final failure):
        logWarning('Words not exported: $failure');
        emit(
          state.copyWith(
            uiState: state.uiState.copyWith(exportError: () => failure),
          ),
        );
    }
  }

  void _onLookupClosed(WordsLookupClosed event, Emitter<WordsState> emit) {
    if (state.uiState.shouldResume) _playbackService.resume();
    _emitClosed(emit);
  }

  // The next song plays by itself: nothing to resume.
  void _onSongChanged(WordsSongChanged event, Emitter<WordsState> emit) =>
      _emitClosed(emit);

  void _onLineSelected(WordsLineSelected event, Emitter<WordsState> emit) =>
      _emitClosed(emit);

  void _emitClosed(Emitter<WordsState> emit) => emit(
    state.copyWith(
      screenData: state.screenData.copyWith(meaning: () => null),
      formInput: const WordsFormInput(),
      uiState: const WordsUiState(),
    ),
  );

  @override
  Future<void> close() async {
    await _songSubscription.cancel();
    return super.close();
  }
}
