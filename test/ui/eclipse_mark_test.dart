import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paroles/ui/shared/theme/app_motion.dart';
import 'package:paroles/ui/shared/widgets/eclipse_mark.dart';

void main() {
  Widget mark(String songId, {bool isCalm = false}) => MediaQuery(
    data: MediaQueryData(disableAnimations: isCalm),
    child: Center(child: EclipseMark(songId: songId)),
  );

  testWidgets('keeps glowing, and turns for a new song', (tester) async {
    await tester.pumpWidget(mark('one'));
    await tester.pump(AppMotion.moonGlow * 3);
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpWidget(mark('two'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
  });

  testWidgets('stays still with reduced motion', (tester) async {
    await tester.pumpWidget(mark('one', isCalm: true));
    await tester.pumpWidget(mark('two', isCalm: true));
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });
}
