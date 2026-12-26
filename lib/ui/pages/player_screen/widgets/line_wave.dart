import 'dart:math';

import 'package:flutter/foundation.dart';

import 'package:lune/ui/shared/theme/app_motion.dart';

// Lines this far down the wave set off together.
const _longestWaveSteps = 7;
const _stepSeconds = .004;
// Nearer and slower than this, a line has arrived: too little to be seen.
const _restPixels = .05;
const _restPixelsPerSecond = 2.0;

/// How far each line is from its place while the lyrics follow the song.
class LineWave {
  final _lines = <_Line>[];

  ValueListenable<double> shiftOf(int index) => _lines[index].shift;

  /// Changes only as a line sets off and arrives.
  ValueListenable<bool> isMoving(int index) => _lines[index].isMoving;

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
      line.isMoving.value = line.shift.value != 0;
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
      line.isMoving.dispose();
    }
  }
}

class _Line {
  final shift = ValueNotifier<double>(0);
  final isMoving = ValueNotifier(false);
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
      at += speed * step;
    }
    if (at.abs() < _restPixels && speed.abs() < _restPixelsPerSecond) {
      at = 0;
      speed = 0;
      isMoving.value = false;
    }
    shift.value = at;
  }
}
