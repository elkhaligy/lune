import 'package:flutter_test/flutter_test.dart';
import 'package:lune/repositories/responses/lrclib_record_response.dart';
import 'package:lune/services/lyrics/lrc_parser.dart';
import 'package:lune/services/lyrics/lyrics_mapping.dart';
import 'package:lune/services/singing/word_timing.dart';
import 'package:lune/services/thin_models/lyric_line_thin_model.dart';
import 'package:lune/services/thin_models/lyrics_thin_model.dart';
import 'package:lune/services/thin_models/word_start_thin_model.dart';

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

  test('counts syllables for Russian, Arabic, Hebrew and Japanese words', () {
    expect(countSyllables('я'), 1);
    expect(countSyllables('небо'), 2);
    expect(countSyllables('голоса'), 3);
    expect(countSyllables('حب'), 1);
    expect(countSyllables('حبيبي'), 3);
    expect(countSyllables('أسامينا'), 4);
    expect(countSyllables('שלום'), 2);
    expect(countSyllables('さくら'), 3);
  });

  test('waits at an Arabic comma', () {
    const line = LyricLineThinModel('يا ليل، يا عين', startSeconds: 0);
    // "يا" (1 syl) + "ليل،" (2 syl) ends at 0.9s, then pauses 0.24s until 1.14s.
    expect(share(line, .95), share(line, 1.05));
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

  test('gives a word timed too short room from its neighbours', () {
    const line = LyricLineThinModel(
      'un deux trois six dix',
      startSeconds: 0,
      wordStarts: [
        WordStartThinModel(0, 0),
        WordStartThinModel(3, 1),
        WordStartThinModel(8, 1.03),
        WordStartThinModel(14, 2),
        WordStartThinModel(18, 3),
      ],
      endSeconds: 4,
    );
    // "deux" was given 30 ms: it is still being filled after 100.
    expect(share(line, 1.1), lessThan(8 / 21));
  });

  test('estimates a line whose word times nobody could sing', () {
    const timed = LyricLineThinModel(
      'je ne pense que toi',
      startSeconds: 0,
      wordStarts: [
        WordStartThinModel(0, 0),
        WordStartThinModel(3, .03),
        WordStartThinModel(6, .08),
        WordStartThinModel(12, .5),
        WordStartThinModel(16, 1),
      ],
    );
    const plain = LyricLineThinModel('je ne pense que toi', startSeconds: 0);
    expect(share(timed, .5), share(plain, .5));
  });

  test('changes speed smoothly from word to word', () {
    const line = LyricLineThinModel(
      'un deux trois',
      startSeconds: 0,
      wordStarts: [
        WordStartThinModel(0, 0),
        WordStartThinModel(3, 2),
        WordStartThinModel(8, 2.5),
      ],
      endSeconds: 3,
    );
    double speed(double at) =>
        (share(line, at + .001) - share(line, at)) / .001;
    expect(speed(2), closeTo(speed(1.999), speed(2) * .1));
    var last = 0.0;
    for (var at = 0.0; at <= 3; at += .01) {
      expect(share(line, at), greaterThanOrEqualTo(last));
      last = share(line, at);
    }
    expect(last, closeTo(1, .001));
  });

  test('rests between a word that ended and the next', () {
    const line = LyricLineThinModel(
      'un deux',
      startSeconds: 0,
      wordStarts: [WordStartThinModel(0, 0, 1), WordStartThinModel(3, 2)],
      endSeconds: 3,
    );
    expect(share(line, 1.2), closeTo(3 / 7, .001));
    expect(share(line, 1.8), closeTo(3 / 7, .001));
  });
}
