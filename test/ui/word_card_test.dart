import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paroles/app/paroles_app.dart';
import 'package:paroles/app/service_locator.dart';
import 'package:paroles/ui/shared/widgets/window_bar.dart';

import '../fakes.dart';

void main() {
  late FakePlayerRepository player;

  Future<void> settle(WidgetTester tester) async {
    for (var round = 0; round < 8; round++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(900, 700)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    player = FakePlayerRepository()..positionSeconds = 14;
    await getIt.reset();
    setupServiceLocator(
      playerRepository: player,
      lrclibApiRepository: FakeLrclibApiRepository(),
      translateApiRepository: FakeTranslateApiRepository(
        (word) => 'meaning of $word',
      ),
      lyricsLocalRepository: FakeLyricsLocalRepository(storedLyrics),
      coverApiRepository: FakeCoverApiRepository(),
      coverLocalRepository: FakeCoverLocalRepository(),
      savedWordsLocalRepository: FakeSavedWordsLocalRepository(),
      exportLocalRepository: FakeExportLocalRepository(),
    );
    await tester.pumpWidget(
      ParolesApp(
        windowBar: (songId, actions) =>
            WindowBar(songId: songId, actions: actions),
      ),
    );
    await settle(tester);
  }

  // A point on the first word of a line.
  Offset firstWordOf(WidgetTester tester, String translation) =>
      tester.getTopLeft(find.text(translation)) + const Offset(20, -28);

  // Which word sits there depends on the font, so only the change is checked.
  String? shownMeaning(WidgetTester tester) {
    final found = find.textContaining('meaning of');
    return found.evaluate().isEmpty ? null : tester.widget<Text>(found).data;
  }

  testWidgets('moves to another word while the card is open', (tester) async {
    await open(tester);
    await tester.tapAt(firstWordOf(tester, 'one for every time'));
    await settle(tester);
    final first = shownMeaning(tester);
    expect(first, isNotNull);

    await tester.tapAt(
      firstWordOf(tester, 'I count the lights'),
      buttons: kSecondaryButton,
    );
    await settle(tester);
    expect(shownMeaning(tester), isNot(anyOf(isNull, first)));
    expect(player.isPlaying, isFalse);

    // Beside the cover, on nothing: puts the card away and resumes.
    await tester.tapAt(const Offset(12, 300));
    await settle(tester);
    expect(shownMeaning(tester), isNull);
    expect(player.isPlaying, isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('closes when another line is played', (tester) async {
    await open(tester);
    await tester.tapAt(firstWordOf(tester, 'one for every time'));
    await settle(tester);
    expect(shownMeaning(tester), isNotNull);
    await tester.tap(find.text('streets on the glass'));
    await settle(tester);
    expect(shownMeaning(tester), isNull);
    expect(player.played, [4]);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('shows saved words on a wall, and removes them', (tester) async {
    await open(tester);
    await tester.tapAt(firstWordOf(tester, 'one for every time'));
    await settle(tester);
    await tester.tap(find.text('Save word'));
    await settle(tester);

    await tester.tap(find.byTooltip('My words'));
    await settle(tester);
    expect(find.text('1 word from your songs'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded).last);
    await settle(tester);
    expect(find.text('0 words from your songs'), findsOneWidget);

    // Beside the popup.
    await tester.tapAt(const Offset(10, 400));
    await settle(tester);
    expect(find.text('My words'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
