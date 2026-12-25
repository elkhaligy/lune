import 'package:flutter_test/flutter_test.dart';
import 'package:paroles/services/lyrics_service.dart';
import 'package:paroles/services/playback_service.dart';
import 'package:paroles/services/singing_service.dart';
import 'package:paroles/ui/pages/player_screen/blocs/lyrics/lyrics_bloc.dart';
import 'package:paroles/ui/pages/player_screen/blocs/lyrics/lyrics_event.dart';
import 'package:paroles/ui/pages/player_screen/blocs/lyrics/lyrics_load_status.dart';

import '../fakes.dart';

Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  late FakePlayerRepository player;
  late LyricsBloc bloc;

  setUp(() async {
    player = FakePlayerRepository();
    bloc = LyricsBloc(
      playbackService: PlaybackService(player),
      lyricsService: LyricsService(
        FakeLrclibApiRepository(),
        FakeTranslateApiRepository(),
        FakeLyricsLocalRepository(storedLyrics),
      ),
      singingService: const SingingService(),
    );
    await settle();
  });
  tearDown(() => bloc.close());

  Future<void> add(LyricsEvent event) async {
    bloc.add(event);
    await settle();
  }

  test('follows the position', () async {
    player.positionSeconds = 9;
    await add(const LyricsPositionTicked());
    expect(bloc.state.uiState.currentLineIndex, 2);
  });

  test('a new frame moves the glow and the line', () async {
    player.positionSeconds = 1;
    await add(const LyricsPositionTicked());
    final share = bloc.state.uiState.sungShare;
    player.positionSeconds = 2;
    await add(const LyricsGlowTicked());
    expect(bloc.state.uiState.sungShare, greaterThan(share));
    player.positionSeconds = 9;
    await add(const LyricsGlowTicked());
    expect(bloc.state.uiState.currentLineIndex, 2);
  });

  test('a new frame leaves repeating to the slower tick', () async {
    await add(const LyricsPositionTicked());
    await add(const LyricsLoopToggled());
    player.positionSeconds = 4.1;
    await add(const LyricsGlowTicked());
    expect(player.played, isEmpty);
    expect(bloc.state.uiState.currentLineIndex, 0);
  });

  test('plays the line that is selected', () async {
    await add(const LyricsLineSelected(3));
    expect(player.played, [12]);
  });

  test('repeats the current line when looping', () async {
    await add(const LyricsPositionTicked());
    await add(const LyricsLoopToggled());
    player.positionSeconds = 4.1;
    await add(const LyricsPositionTicked());
    expect(player.played, [0]);
    expect(bloc.state.uiState.currentLineIndex, 0);
  });

  test('keeps what the reader picked when the player closes', () async {
    await add(const LyricsLoopToggled());
    await add(const LyricsTranslationToggled());
    player
      ..isRunning = false
      ..currentTrack = null
      ..controller.add(null);
    await settle();
    await settle();
    expect(bloc.state.formInput.isLooping, isTrue);
    expect(bloc.state.formInput.showsTranslation, isFalse);
  });

  test('says when Spotify is closed', () async {
    player
      ..isRunning = false
      ..currentTrack = null
      ..controller.add(null);
    await settle();
    await settle();
    expect(bloc.state.uiState.loadStatus, LyricsLoadStatus.playerClosed);
    expect(bloc.state.screenData.lyrics, isNull);
  });
}
