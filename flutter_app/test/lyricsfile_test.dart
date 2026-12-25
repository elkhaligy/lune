import 'package:flutter_test/flutter_test.dart';
import 'package:paroles/domain/lyrics.dart';
import 'package:paroles/repositories/lrclib_library.dart';

const file = '''
version: '1.0'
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
  test('adds word times and the line end, keeping the gaps', () {
    final lines = candidateFromRecord({
      'syncedLyrics': '[00:01.00] Un deux\n[00:09.00] ',
      'lyricsfile': file,
    }).timedLyrics!.lines;
    expect(lines.first.wordStarts, const [
      WordStart(0, 1),
      WordStart(3, 2.5, 4),
    ]);
    expect(lines.first.endSeconds, 4);
    expect(lines.last.text, '');
  });

  test('keeps the line times when the file is unreadable', () {
    final lines = candidateFromRecord({
      'syncedLyrics': '[00:01.00] Un',
      'lyricsfile': 'lines: [',
    }).timedLyrics!.lines;
    expect(lines.single.wordStarts, isEmpty);
  });
}
