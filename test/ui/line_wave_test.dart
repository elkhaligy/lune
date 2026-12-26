import 'package:flutter_test/flutter_test.dart';
import 'package:lune/ui/pages/player_screen/widgets/line_wave.dart';

void main() {
  test('a line slows all the way into its place', () {
    for (final distance in [180.0, -180.0]) {
      final wave = LineWave()
        ..resize(1)
        ..push(distance, 0);
      final shift = wave.shiftOf(0);
      final steps = <double>[];
      var last = shift.value;
      while (wave.advance(const Duration(microseconds: 16667))) {
        steps.add((shift.value - last).abs());
        last = shift.value;
      }
      expect(shift.value, 0);
      expect(wave.isMoving(0).value, isFalse);
      expect(steps.length, lessThan(120));
      // No dead stop: the last steps are too small to see.
      expect(steps.sublist(steps.length - 5), everyElement(lessThan(.15)));
    }
  });
}
