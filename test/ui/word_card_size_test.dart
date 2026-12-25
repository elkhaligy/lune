import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paroles/ui/pages/player_screen/widgets/lyric_line_view.dart';
import 'package:paroles/ui/pages/player_screen/widgets/word_card.dart';

void main() {
  var closed = 0;

  testWidgets('the card keeps its size while the meaning arrives', (
    tester,
  ) async {
    Future<Size> show(String? meaning, {int saved = 0, bool failed = false}) =>
        tester
            .pumpWidget(
              MaterialApp(
                home: Center(
                  child: WordCard(
                    word: 'pluie',
                    meaning: meaning,
                    hasFailed: failed,
                    isSaved: saved > 0,
                    savedCount: saved,
                    onSaveToggled: () {},
                    onRetry: () {},
                    onClose: () => closed++,
                  ),
                ),
              ),
            )
            .then((_) => tester.getSize(find.byType(WordCard)));

    final loading = await show(null);
    expect(await show('rain'), loading);
    expect(await show('rain', saved: 1), loading);
    expect(await show('a long meaning that needs a second line'), loading);
    expect(await show(null, failed: true), loading);
    await tester.tap(find.byTooltip('Close'));
    expect(closed, 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the line being sung keeps its size under the pointer', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LyricLineView(
            text: 'La pluie',
            translation: 'The rain',
            distance: 0,
            progress: null,
            isSung: true,
            showsTranslation: true,
            onSelected: null,
          ),
        ),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.byType(LyricLineView)));
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 1);
  });
}
