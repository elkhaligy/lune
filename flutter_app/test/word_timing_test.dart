import 'package:flutter_test/flutter_test.dart';
import 'package:paroles/domain/lyrics.dart';
import 'package:paroles/domain/word_timing.dart';
import 'package:paroles/repositories/lrc_parser.dart';

double share(LyricLine line, double position, {double end = 30}) => sungShare(
  line,
  positionSeconds: position,
  lineEndSeconds: end,
  secondsPerSyllable: .3,
);

void main() {
  test('leaves out the silent e of French words', () {
    expect(countSyllables('fenêtre'), 2);
    expect(countSyllables('lumières'), 2);
    expect(countSyllables('je'), 1);
    expect(countSyllables('été'), 2);
  });

  test('finishes singing long before a break ends', () {
    const line = LyricLine('la pluie', startSeconds: 0);
    expect(share(line, 0), 0);
    expect(share(line, 2), 1);
  });

  test('waits at a comma', () {
    const line = LyricLine('non, merci', startSeconds: 0);
    expect(share(line, .35), share(line, .5));
  });

  test('follows word times when the song has them', () {
    final line = parseLrc('[00:01.00] <00:01.00> un <00:05.00> deux').single;
    expect(line.text, 'un deux');
    expect(line.wordStarts, const [WordStart(0, 1), WordStart(3, 5)]);
    expect(share(line, 4.99), closeTo(3 / 7, .01));
  });

  test('takes the singing speed from the lines, not the breaks', () {
    const lyrics = Lyrics([
      LyricLine('la la', startSeconds: 0), // 2.5 syllables with the held one
      LyricLine('la la', startSeconds: 1),
      LyricLine('la la', startSeconds: 2),
      LyricLine('la la', startSeconds: 40),
    ]);
    expect(secondsPerSyllable(lyrics), closeTo(.4, .001));
  });
}
