import 'package:flutter_test/flutter_test.dart';
import 'package:lune/ui/pages/player_screen/widgets/line_wave.dart';

void main() {
  test('a line ends at a pixel a frame, without creeping', () {
    for (final distance in [180.0, -180.0]) {
      final wave = LineWave()
        ..resize(1)
        ..push(distance, 0);
      final shift = wave.shiftOf(0);
      var last = shift.value;
      var frames = 0;
      while (wave.advance(const Duration(microseconds: 16667))) {
        // Near the end, every frame but the landing moves about a pixel.
        if (shift.value.abs() < 8) {
          expect((shift.value - last).abs(), greaterThan(.95));
        }
        last = shift.value;
        frames++;
      }
      expect(shift.value, 0);
      expect(frames, lessThan(90));
    }
  });
}
