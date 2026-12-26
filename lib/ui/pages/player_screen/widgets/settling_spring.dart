import 'package:flutter/physics.dart';

import 'package:lune/ui/shared/theme/app_motion.dart';

// How near the end the spring may be left for the even last stretch.
const _lastPixels = 12.0;
const _searchStepSeconds = .002;
const _longestSeconds = 5.0;

/// A spring that does not creep to its end: once it is nearly there and has
/// slowed to a pixel a frame, it keeps that speed and stops.
class SettlingSpring extends Simulation {
  SettlingSpring(
    SpringDescription spring,
    double start,
    this.end,
    double velocity,
  ) : _spring = SpringSimulation(spring, start, end, velocity) {
    while (_handOver < _longestSeconds && !_isCreeping(_handOver)) {
      _handOver += _searchStepSeconds;
    }
  }

  final double end;
  final SpringSimulation _spring;
  double _handOver = 0; // seconds until the spring lets go

  bool _isCreeping(double time) =>
      (end - _spring.x(time)).abs() <= _lastPixels &&
      _spring.dx(time).abs() <= AppMotion.slowestScrollPerSecond;

  double get _left => end - _spring.x(_handOver);

  double _covered(double time) =>
      (time - _handOver) * AppMotion.slowestScrollPerSecond;

  @override
  double x(double time) {
    if (time < _handOver) return _spring.x(time);
    if (_covered(time) >= _left.abs()) return end;
    return end - _left + _covered(time) * _left.sign;
  }

  @override
  double dx(double time) {
    if (time < _handOver) return _spring.dx(time);
    return isDone(time) ? 0 : AppMotion.slowestScrollPerSecond * _left.sign;
  }

  @override
  bool isDone(double time) =>
      time >= _handOver && _covered(time) >= _left.abs();
}
