import 'package:flutter_test/flutter_test.dart';
import 'package:paroles/core/app_failure.dart';
import 'package:paroles/services/playback_service.dart';
import 'package:paroles/services/word_service.dart';
import 'package:paroles/ui/pages/player_screen/blocs/words/words_bloc.dart';
import 'package:paroles/ui/pages/player_screen/blocs/words/words_event.dart';

import '../fakes.dart';

Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  late FakePlayerRepository player;
  late FakeSavedWordsLocalRepository storage;
  late FakeExportLocalRepository exports;
  late WordsBloc bloc;

  setUp(() async {
    player = FakePlayerRepository();
    storage = FakeSavedWordsLocalRepository();
    exports = FakeExportLocalRepository();
    bloc = WordsBloc(
      wordService: WordService(
        FakeTranslateApiRepository((word) => 'meaning of $word'),
        storage,
        exports,
      ),
      playbackService: PlaybackService(player),
    );
    await settle();
  });
  tearDown(() => bloc.close());

  Future<void> add(WordsEvent event) async {
    bloc.add(event);
    await settle();
    await settle();
  }

  test('holds the song while a word is looked at', () async {
    await add(const WordsWordTapped('L’été,', pausesSong: true));
    expect(bloc.state.formInput.word, 'été');
    expect(bloc.state.screenData.meaning, 'meaning of été');
    expect(player.isPlaying, isFalse);
    await add(const WordsWordTapped('pluie', pausesSong: true));
    expect(player.isPlaying, isFalse);
    await add(const WordsLookupClosed());
    expect(player.isPlaying, isTrue);
    expect(bloc.state.formInput.word, isNull);
  });

  test('stays open when the player reports the pause', () async {
    await add(const WordsWordTapped('pluie', pausesSong: true));
    player.controller.add(null);
    await settle();
    await settle();
    expect(bloc.state.formInput.word, 'pluie');
  });

  test('leaves a paused song paused', () async {
    player.isPlaying = false;
    await add(const WordsWordTapped('pluie', pausesSong: true));
    await add(const WordsLookupClosed());
    expect(player.isPlaying, isFalse);
  });

  test('lets the song play on for a right click', () async {
    await add(const WordsWordTapped('pluie', pausesSong: false));
    expect(player.isPlaying, isTrue);
    expect(bloc.state.screenData.meaning, 'meaning of pluie');
    await add(const WordsLookupClosed());
    expect(player.isPlaying, isTrue);
  });

  test('saves a word, and forgets it on a second press', () async {
    await add(const WordsWordTapped('pluie', pausesSong: true));
    await add(const WordsSaveToggled());
    expect(bloc.state.screenData.savedWords.single.word, 'pluie');
    expect(storage.content, contains('meaning of pluie'));
    await add(const WordsSaveToggled());
    expect(bloc.state.screenData.savedWords, isEmpty);
  });

  test('keeps the line and song, forgets and exports words', () async {
    await add(
      const WordsWordTapped(
        'pluie',
        pausesSong: false,
        line: 'La pluie dessine',
      ),
    );
    await add(const WordsSaveToggled());
    await add(const WordsExportRequested());
    expect(bloc.state.uiState.exportedPath, '/exports/paroles-words.txt');
    expect(
      exports.content,
      'pluie - meaning of pluie\n    La pluie dessine\n    Les Fenêtres\n',
    );
    await add(const WordsWordForgotten('pluie'));
    expect(bloc.state.screenData.savedWords, isEmpty);
  });

  test('says when the file cannot be written', () async {
    exports.fails = true;
    await add(const WordsExportRequested());
    expect(bloc.state.uiState.exportError, const StorageFailure());
  });
}
