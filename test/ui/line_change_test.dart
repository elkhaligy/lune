import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lune/services/thin_models/lyric_line_thin_model.dart';
import 'package:lune/services/thin_models/lyrics_thin_model.dart';
import 'package:lune/ui/pages/player_screen/widgets/lyrics_view.dart';

void main() {
  testWidgets('glides to the next line, moving on every frame', (tester) async {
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
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;

    await show(6);
    final steps = <double>[];
    var last = position.pixels;
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      steps.add(position.pixels - last);
      last = position.pixels;
    }
    // ignore: avoid_print
    print(steps.map((step) => step.toStringAsFixed(1)).join(' '));
    expect(steps.skip(2).where((step) => step < .5), isEmpty);
  });
}
