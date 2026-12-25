/// Estimates the position in a song between the moments the player reports it.
class PlaybackClock {
  static const _jumpSeconds = .5;

  PlaybackClock() {
    _watch.start();
  }

  final _watch = Stopwatch();
  double _knownPosition = 0;
  bool _isRunning = false;

  double get positionSeconds => _isRunning
      ? _knownPosition + _watch.elapsedMicroseconds / 1e6
      : _knownPosition;

  void setPosition(double seconds) {
    _knownPosition = seconds;
    _watch.reset();
  }

  /// Takes in the player's regular report. Reports are a little late and
  /// uneven, so a small difference is closed gently and the words don't jitter.
  void correct(double seconds) {
    final difference = seconds - positionSeconds;
    final isJump = !_isRunning || difference.abs() > _jumpSeconds;
    setPosition(isJump ? seconds : positionSeconds + difference * .2);
  }

  void setRunning(bool isRunning) {
    setPosition(positionSeconds);
    _isRunning = isRunning;
  }
}
