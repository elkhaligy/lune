import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lune/ui/pages/player_screen/widgets/lyric_line_view.dart';
import 'package:lune/ui/shared/theme/app_motion.dart';

void main() {
  testWidgets('a translation that arrives later grows in', (tester) async {
    Future<void> show(String translation) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: LyricLineView(
              text: 'la nuit',
              translation: translation,
              distance: 0,
              progress: null,
              isSung: false,
              showsTranslation: true,
              onSelected: null,
            ),
          ),
        ),
      ),
    );
    double height() => tester.getSize(find.byType(LyricLineView)).height;

    await show('');
    final before = height();
    await show('the night');
    await tester.pump(AppMotion.line ~/ 4);
    final during = height();
    await tester.pumpAndSettle();
    expect(during, greaterThan(before));
    expect(during, lessThan(height()));
  });
}
