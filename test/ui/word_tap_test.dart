import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paroles/ui/pages/player_screen/widgets/lyric_line_view.dart';

void main() {
  final picked = <String>[];
  var played = 0;
  Widget line({required bool isCurrent}) => MaterialApp(
    home: Scaffold(
      body: LyricLineView(
        text: 'La pluie',
        translation: '',
        distance: isCurrent ? 0 : 1,
        progress: null,
        isSung: true,
        showsTranslation: true,
        onSelected: () => played++,
        onWordTapped: (token, _, pausesSong) =>
            picked.add('$token $pausesSong'),
      ),
    ),
  );
  setUp(() {
    picked.clear();
    played = 0;
  });

  // A point on the first word.
  Offset onText(WidgetTester tester) =>
      tester.getTopLeft(find.byType(CustomPaint).last) + const Offset(8, 20);

  testWidgets('picks a word on the line being sung', (tester) async {
    await tester.pumpWidget(line(isCurrent: true));
    await tester.tapAt(onText(tester));
    expect(picked, ['La true']);
    expect(played, 0);
  });

  testWidgets('plays from another line, unless right clicked', (tester) async {
    await tester.pumpWidget(line(isCurrent: false));
    await tester.pumpAndSettle();
    await tester.tapAt(onText(tester));
    expect(played, 1);
    expect(picked, isEmpty);
    await tester.tapAt(onText(tester), buttons: 2);
    expect(picked, ['La false']);
  });
}
