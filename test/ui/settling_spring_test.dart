import 'package:flutter_test/flutter_test.dart';
import 'package:lune/ui/pages/player_screen/widgets/settling_spring.dart';
import 'package:lune/ui/shared/theme/app_motion.dart';

void main() {
  test('covers its last pixels one a frame, then stops', () {
    for (final end in [300.0, -300.0]) {
      final spring = SettlingSpring(AppMotion.follow, 0, end, 0);
      var last = 0.0;
      var frame = 1;
      while (!spring.isDone(frame / 60)) {
        final here = spring.x(frame / 60);
        // Past the slow start, never less than about a pixel.
        if ((end - here).abs() < 100) {
          expect((here - last).abs(), greaterThan(.95));
        }
        last = here;
        frame++;
      }
      expect(spring.x(frame / 60), end);
      expect(frame / 60, lessThan(1.5));
    }
  });
}
