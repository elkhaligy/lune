import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lune/ui/pages/player_screen/widgets/scaled_picture.dart';

void main() {
  testWidgets('is text at full size, and a picture when scaled', (
    tester,
  ) async {
    Future<void> show({required bool isFullSize}) => tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: ScaledPicture(
            isFullSize: isFullSize,
            content: 'la nuit',
            child: const Text('la nuit'),
          ),
        ),
      ),
    );
    bool isPicture() => tester
        .widget<SnapshotWidget>(find.byType(SnapshotWidget))
        .controller
        .allowSnapshotting;

    await show(isFullSize: false);
    expect(isPicture(), isTrue);
    await show(isFullSize: true);
    // Still a picture while it grows.
    expect(isPicture(), isTrue);
    await tester.pumpAndSettle();
    expect(isPicture(), isFalse);
    await show(isFullSize: false);
    expect(isPicture(), isTrue);
  });
}
