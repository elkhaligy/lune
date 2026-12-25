import 'package:flutter_test/flutter_test.dart';
import 'package:paroles/services/singing_service.dart';
import 'package:paroles/services/thin_models/lyric_line_thin_model.dart';
import 'package:paroles/services/thin_models/lyrics_thin_model.dart';

import '../fakes.dart';

void main() {
  const service = SingingService();
  at(double position, {int? looped}) => service.buildSinging(
    storedLyrics,
    positionSeconds: position,
    songDurationSeconds: 32,
    secondsPerSyllable: .3,
    loopedLineIndex: looped,
  );

  test('tells a song timed word by word from an estimated one', () {
    expect(service.isWordTimed(storedLyrics), isTrue);
    final estimated = LyricsThinModel([
      for (final line in storedLyrics.lines)
        LyricLineThinModel(line.text, startSeconds: line.startSeconds),
    ], isTimed: true);
    expect(service.isWordTimed(estimated), isFalse);
  });

  test('follows the position', () {
    expect(at(9).lineIndex, 2);
    expect(at(9).sungShare, greaterThan(0));
  });

  test('asks to repeat a looped line that just ended', () {
    expect(at(4.1, looped: 0).repeatFromSeconds, 0);
    expect(at(4.1, looped: 0).lineIndex, 0);
  });

  test('lets the reader seek away from a looped line', () {
    expect(at(20, looped: 0).repeatFromSeconds, isNull);
  });
}
