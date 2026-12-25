import 'package:flutter_test/flutter_test.dart';
import 'package:paroles/repositories/responses/lrclib_record_response.dart';
import 'package:paroles/services/lyrics/lrc_parser.dart';
import 'package:paroles/services/lyrics/lyrics_mapping.dart';
import 'package:paroles/services/singing/word_timing.dart';
import 'package:paroles/services/thin_models/lyric_line_thin_model.dart';
import 'package:paroles/services/thin_models/lyrics_thin_model.dart';
import 'package:paroles/services/thin_models/word_start_thin_model.dart';

double share(LyricLineThinModel line, double position) => sungShare(
  line,
  positionSeconds: position,
  lineEndSeconds: 30,
  secondsPerSyllable: .3,
);

const lyricsfile = '''
lines:
- text: Un deux
  start_ms: 1000
  end_ms: 4000
  words:
  - text: 'Un '
    start_ms: 1000
  - text: deux
    start_ms: 2500
''';

void main() {
  test('leaves out the silent e of French words', () {
    expect(countSyllables('fenêtre'), 2);
    expect(countSyllables('je'), 1);
    expect(countSyllables('été'), 2);
  });

  test('finishes singing long before a break ends', () {
    const line = LyricLineThinModel('la pluie', startSeconds: 0);
    expect(share(line, 0), 0);
    expect(share(line, 2), 1);
  });

  test('waits at a comma', () {
    const line = LyricLineThinModel('non, merci', startSeconds: 0);
    expect(share(line, .35), share(line, .5));
  });

  test('follows word times written in the lines', () {
    final line = parseLrc('[00:01.00] <00:01.00> un <00:05.00> deux').single;
    expect(line.text, 'un deux');
    expect(share(line, 4.99), closeTo(3 / 7, .01));
  });

  test('adds word times from a lyricsfile, keeping the gaps', () {
    final lines = candidateFromResponse(
      const LrclibRecordResponse(
        syncedLyrics: '[00:01.00] Un deux\n[00:09.00] ',
        lyricsfile: lyricsfile,
      ),
    ).timedLyrics!.lines;
    expect(lines.first.wordStarts, const [
      WordStartThinModel(0, 1),
      WordStartThinModel(3, 2.5, 4),
    ]);
    expect(lines.first.endSeconds, 4);
    expect(lines.last.text, '');
  });

  test('starts the words with the line, keeping their rhythm', () {
    // The two forms of one record can disagree by more than a second.
    final lines = candidateFromResponse(
      const LrclibRecordResponse(
        syncedLyrics: '[00:00.20] Un deux',
        lyricsfile: lyricsfile,
      ),
    ).timedLyrics!.lines;
    expect(lines.single.wordStarts, const [
      WordStartThinModel(0, .2),
      WordStartThinModel(3, 1.7, 3.2),
    ]);
    expect(lines.single.endSeconds, 3.2);
  });

  test('takes the singing speed from the lines, not the breaks', () {
    const lyrics = LyricsThinModel([
      LyricLineThinModel('la la', startSeconds: 0),
      LyricLineThinModel('la la', startSeconds: 1),
      LyricLineThinModel('la la', startSeconds: 2),
      LyricLineThinModel('la la', startSeconds: 40),
    ], isTimed: true);
    expect(secondsPerSyllable(lyrics), closeTo(.4, .001));
  });
}
