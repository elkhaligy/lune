/// Where the voice is in a line at any moment, drawn through its word times.
///
/// The speed changes gradually, and the voice never goes backwards.
class VoiceCurve {
  /// [seconds] rise strictly, [letters] never fall.
  VoiceCurve(this._seconds, this._letters)
    : _speeds = _speedsAt(_seconds, _letters);

  final List<double> _seconds;
  final List<double> _letters;
  final List<double> _speeds; // letters per second

  double letterAt(double second) {
    if (second <= _seconds.first) return _letters.first;
    if (second >= _seconds.last) return _letters.last;
    final from = _seconds.lastIndexWhere((s) => s <= second);
    final length = _seconds[from + 1] - _seconds[from];
    final t = (second - _seconds[from]) / length;
    final back = 1 - t;
    // A cubic Hermite spline.
    return _letters[from] * (1 + 2 * t) * back * back +
        _speeds[from] * length * t * back * back +
        _letters[from + 1] * (3 - 2 * t) * t * t -
        _speeds[from + 1] * length * t * t * back;
  }

  /// The harmonic mean of the speeds on each side of a point, which keeps the
  /// curve from overshooting (Fritsch and Carlson).
  static List<double> _speedsAt(List<double> seconds, List<double> letters) {
    final between = [
      for (var index = 0; index + 1 < seconds.length; index++)
        (letters[index + 1] - letters[index]) /
            (seconds[index + 1] - seconds[index]),
    ];
    return [
      between.first,
      for (var index = 1; index < between.length; index++)
        between[index - 1] == 0 || between[index] == 0
            ? 0
            : 2 / (1 / between[index - 1] + 1 / between[index]),
      between.last,
    ];
  }
}
