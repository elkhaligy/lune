import 'package:flutter_test/flutter_test.dart';
import 'package:paroles/blocs/lyrics/lyrics_bloc.dart';
import 'package:paroles/blocs/lyrics/lyrics_event.dart';
import 'package:paroles/blocs/lyrics/lyrics_state.dart';
import 'package:paroles/domain/lyrics.dart';
import 'package:paroles/domain/song_matching.dart';
import 'package:paroles/domain/track.dart';
import 'package:paroles/repositories/lrc_parser.dart';
import 'package:paroles/services/lyrics_finder.dart';
import 'package:paroles/services/lyrics_loader.dart';
import 'package:paroles/services/lyrics_translator.dart';

import 'fakes.dart';

LyricsLoader loader() => LyricsLoader(
  FakeStorage(storedLyrics),
  LyricsFinder(FakeLibrary()),
  LyricsTranslator(FakeTranslator((text) => text), 'en'),
);

Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  test('reads timed lines, repeated times included', () {
    final lines = parseLrc('[00:02.50][00:01.00] Un\n[ar:x]');
    expect(lines.map((line) => line.startSeconds), [1.0, 2.5]);
  });

  test('picks the same song whatever the accents and version', () {
    const lyrics = Lyrics([LyricLine('Un', startSeconds: 1)]);
    const wanted = Track(
      id: 'id',
      title: 'Été',
      artist: 'Zoé',
      durationSeconds: 200,
    );
    const candidate = LyricsCandidate(
      title: 'ete - Remastered 2011',
      artist: 'ZOE',
      durationSeconds: 201,
      timedLyrics: lyrics,
    );
    expect(chooseBestLyrics([candidate], wanted), lyrics);
  });

  test('splits batches when the translator merges lines', () async {
    final translator = LyricsTranslator(
      FakeTranslator((text) => 'x${text.replaceAll('\n', ' ')}'),
      'en',
    );
    final translated = await translator.translate(
      const Lyrics([LyricLine('un'), LyricLine('deux')]),
    );
    expect(translated.lines.map((line) => line.translation), ['xun', 'xdeux']);
  });

  group('lyrics bloc', () {
    late FakePlayer player;
    late LyricsBloc bloc;
    setUp(() async {
      player = FakePlayer();
      bloc = LyricsBloc(player, loader());
      await settle();
    });
    tearDown(() => bloc.close());

    test('follows the position', () async {
      player.positionSeconds = 9;
      bloc.add(const PositionMoved());
      await settle();
      expect(bloc.state.currentLineIndex, 2);
    });

    test('plays the line that is selected', () async {
      bloc.add(const LineSelected(3));
      await settle();
      expect(player.played, [12]);
    });

    test('repeats the current line when looping', () async {
      bloc
        ..add(const PositionMoved())
        ..add(const LoopToggled());
      await settle();
      player.positionSeconds = 4.1;
      bloc.add(const PositionMoved());
      await settle();
      expect(player.played, [0]);
      expect(bloc.state.currentLineIndex, 0);
    });

    test('says when Spotify is closed', () async {
      player
        ..isRunning = false
        ..currentTrack = null
        ..controller.add(null);
      await settle();
      expect(bloc.state.status, LyricsStatus.playerClosed);
    });
  });
}
