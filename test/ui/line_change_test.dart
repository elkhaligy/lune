import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lune/services/thin_models/lyric_line_thin_model.dart';
import 'package:lune/services/thin_models/lyrics_thin_model.dart';
import 'package:lune/ui/pages/player_screen/widgets/lyric_line_view.dart';
import 'package:lune/ui/pages/player_screen/widgets/lyrics_view.dart';

void main() {
  testWidgets('the next line arrives as a wave, one line after another', (
    tester,
  ) async {
    final lyrics = LyricsThinModel(
      [
        for (var index = 0; index < 20; index++)
          LyricLineThinModel(
            'une ligne inventée qui est assez longue pour tourner $index',
            startSeconds: index * 2,
            translation: 'an invented line long enough to wrap $index',
          ),
      ],
      isTimed: true,
      isTranslated: true,
    );
    Future<void> show(int current) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 460,
              child: LyricsView(
                lyrics: lyrics,
                currentLineIndex: current,
                lineProgress: ValueNotifier(0),
                showsTranslation: true,
                onLineSelected: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await show(5);
    await tester.pumpAndSettle();
    double topOf(int index) => tester
        .getTopLeft(
          find.byWidgetPredicate(
            (widget) =>
                widget is LyricLineView && widget.text.endsWith(' $index'),
          ),
        )
        .dy;
    final before = [topOf(5), topOf(10)];

    await show(6);
    await tester.pump();
    // Nothing has moved on the frame of the change.
    expect(topOf(5), closeTo(before[0], 1));
    for (var frame = 0; frame < 8; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    // The line above has set off; a line further down has barely.
    final moved = [before[0] - topOf(5), before[1] - topOf(10)];
    expect(moved[0], greaterThan(20));
    expect(moved[1], lessThan(moved[0] / 2));

    await tester.pumpAndSettle();
    // A line at rest is drawn the same way as a moving one.
    final transforms = tester.widgetList<Transform>(
      find.ancestor(
        of: find.byWidgetPredicate(
          (widget) => widget is LyricLineView && widget.text.endsWith(' 6'),
        ),
        matching: find.byType(Transform),
      ),
    );
    expect(transforms.map((t) => t.filterQuality), contains(isNotNull));
    expect(before[0] - topOf(5), closeTo(before[1] - topOf(10), 1));
  });
}
