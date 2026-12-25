import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paroles/services/playback_service.dart';
import 'package:paroles/ui/pages/player_screen/widgets/volume_ring.dart';
import 'package:paroles/ui/shared/theme/app_motion.dart';

import '../fakes.dart';

void main() {
  test('keeps the volume between silent and full', () {
    final player = FakePlayerRepository();
    final service = PlaybackService(player)..changeVolume(2);
    expect(player.volume, 1);
    service.changeVolume(-5);
    expect(player.volume, 0);
  });

  testWidgets('shows the level after scrolling, then hides it', (tester) async {
    final changes = <double>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: VolumeRing(
            volume: .65,
            onChanged: changes.add,
            child: const SizedBox.square(dimension: 200),
          ),
        ),
      ),
    );
    final pointer = TestPointer(1, PointerDeviceKind.mouse)
      ..hover(tester.getCenter(find.byType(VolumeRing)));
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, -100)));
    await tester.pump();
    expect(changes.single, closeTo(.1, .001));
    expect(find.text('65%'), findsOneWidget);
    await tester.pump(AppMotion.volumeShown + AppMotion.slow);
    await tester.pumpAndSettle();
    expect(
      tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity).last).opacity,
      0,
    );
  });
}
