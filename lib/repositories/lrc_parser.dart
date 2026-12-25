/// Reads LRC, the text format for timed lyrics: "[01:23.45] Words".
library;

import '../domain/lyrics.dart';

final _lineTime = RegExp(r'\[(\d+):(\d+(?:[.:]\d+)?)\]');
final _wordTime = RegExp(r'<(\d+):(\d+(?:\.\d+)?)>');

/// Returns the lines in the order they are sung. A repeated line may carry several times.
List<LyricLine> parseLrc(String lrcText) {
  final lines = <LyricLine>[];
  for (final rawLine in lrcText.split('\n')) {
    final startTimes = <double>[];
    var textStart = 0;
    while (true) {
      final match = _lineTime.matchAsPrefix(rawLine, textStart);
      if (match == null) break;
      startTimes.add(
        int.parse(match[1]!) * 60 +
            double.parse(match[2]!.replaceAll(':', '.')),
      );
      textStart = match.end;
    }
    final (text, wordStarts) = _readWords(rawLine.substring(textStart));
    lines.addAll([
      for (final start in startTimes)
        LyricLine(
          text,
          startSeconds: start,
          // Word times are absolute, so they only fit a line sung once.
          wordStarts: startTimes.length == 1 ? wordStarts : const [],
        ),
    ]);
  }
  return lines..sort((a, b) => a.startSeconds!.compareTo(b.startSeconds!));
}

/// Takes "<00:01.50>" word times out of a line, noting where each word begins.
(String, List<WordStart>) _readWords(String line) {
  final text = StringBuffer();
  final starts = <WordStart>[];
  var from = 0;
  double? pending;
  void add(String piece) {
    // No space at the start of the line, and never two in a row.
    if (text.isEmpty || text.toString().endsWith(' ')) piece = piece.trimLeft();
    if (piece.trim().isEmpty) {
      text.write(piece);
      return;
    }
    if (pending != null) {
      final indent = piece.length - piece.trimLeft().length;
      starts.add(WordStart(text.length + indent, pending!));
      pending = null;
    }
    text.write(piece);
  }

  for (final match in _wordTime.allMatches(line)) {
    add(line.substring(from, match.start));
    pending = int.parse(match[1]!) * 60 + double.parse(match[2]!);
    from = match.end;
  }
  add(line.substring(from));
  return (text.toString().trimRight(), starts);
}
