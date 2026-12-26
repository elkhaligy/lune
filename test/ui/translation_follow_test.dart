import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lune/services/thin_models/lyric_line_thin_model.dart';
import 'package:lune/services/thin_models/lyrics_thin_model.dart';
import 'package:lune/ui/pages/player_screen/widgets/lyric_line_view.dart';
import 'package:lune/ui/pages/player_screen/widgets/lyrics_view.dart';

void main() {
  testWidgets('the current line stays put as translations arrive', (
    tester,
  ) async {
    Future<void> show({required bool isTranslated}) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LyricsView(
            lyrics: LyricsThinModel(
              [
                for (var index = 0; index < 20; index++)
                  LyricLineThinModel(
                    'ligne $index',
                    startSeconds: index * 2,
                    translation: isTranslated ? 'line $index' : '',
                  ),
              ],
              isTimed: true,
              isTranslated: isTranslated,
            ),
            currentLineIndex: 10,
            lineProgress: ValueNotifier(0),
            showsTranslation: true,
            onLineSelected: (_) {},
          ),
        ),
      ),
    );
    double top() => tester
        .getTopLeft(
          find.byWidgetPredicate(
            (widget) => widget is LyricLineView && widget.text == 'ligne 10',
          ),
        )
        .dy;

    await show(isTranslated: false);
    await tester.pumpAndSettle();
    final before = top();
    await show(isTranslated: true);
    for (var frame = 0; frame < 40; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(top(), closeTo(before, 30));
    }
    await tester.pumpAndSettle();
    expect(top(), closeTo(before, 30));
  });
}
