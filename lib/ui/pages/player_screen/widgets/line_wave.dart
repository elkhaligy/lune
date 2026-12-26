import 'dart:math';

import 'package:flutter/foundation.dart';

import 'package:lune/ui/shared/theme/app_motion.dart';

// Lines this far down the wave set off together.
const _longestWaveSteps = 7;
const _stepSeconds = .004;
// This near, a line that has slowed down covers the rest at an even speed.
const _lastPixels = 12.0;

/// How far each line is from its place while the lyrics follow the song.
class LineWave {
  final _lines = <_Line>[];

  ValueListenable<double> shiftOf(int index) => _lines[index].shift;

  void resize(int count) {
    while (_lines.length < count) {
      _lines.add(_Line());
    }
  }

  /// The list jumped by [distance]: draw every line where it was, and send
  /// them after it one by one.
  void push(double distance, int currentIndex) {
    for (var index = 0; index < _lines.length; index++) {
      final line = _lines[index];
      // The side it is moving toward goes first, so no line runs into another.
      final place = distance > 0 ? index - currentIndex : currentIndex - index;
      if (line.shift.value == 0) {
        line.waitSeconds =
            (place + 2).clamp(0, _longestWaveSteps) *
            AppMotion.waveStep.inMilliseconds /
            1000;
      }
      line.shift.value += distance;
    }
  }

  /// Moves every line on by [time]. False once all have arrived.
  bool advance(Duration time) {
    var isMoving = false;
    for (final line in _lines) {
      if (line.shift.value == 0) continue;
      line.advance(min(time.inMicroseconds / 1e6, .05));
      isMoving = isMoving || line.shift.value != 0;
    }
    return isMoving;
  }

  void dispose() {
    for (final line in _lines) {
      line.shift.dispose();
    }
  }
}

class _Line {
  final shift = ValueNotifier<double>(0);
  double speed = 0;
  double waitSeconds = 0;

  void advance(double seconds) {
    final spring = AppMotion.wave;
    var at = shift.value;
    for (var left = seconds; left > 0; left -= _stepSeconds) {
      final step = min(left, _stepSeconds);
      if (waitSeconds > 0) {
        waitSeconds -= step;
        continue;
      }
      speed += (-spring.stiffness * at - spring.damping * speed) * step;
      const slowest = AppMotion.slowestLinePerSecond;
      if (at.abs() > _lastPixels || speed.abs() > slowest) {
        at += speed * step;
      } else if (at.abs() > slowest * step) {
        speed = -at.sign * slowest;
        at += speed * step;
      } else {
        at = 0;
        speed = 0;
        break;
      }
    }
    shift.value = at;
  }
}
