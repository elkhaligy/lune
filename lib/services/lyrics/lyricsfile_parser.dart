/// Reads the word times in LRCLIB's "lyricsfile", a YAML form of timed lyrics.
library;

import 'package:yaml/yaml.dart';

import 'package:paroles/services/thin_models/lyric_line_thin_model.dart';
import 'package:paroles/services/thin_models/word_start_thin_model.dart';
import 'package:paroles/services/lyrics/text_comparison.dart';

// A word may be timed a little apart from the start of its line.
const _slackSeconds = 1.0;
// With fewer words found than this, the two forms disagree about the line.
const _enoughShare = .7;

final _token = RegExp(r'\S+');

/// Gives each line its word times and end, where the file has them.
///
/// The lines themselves stay as they were, instrumental gaps included. The file
/// often groups them differently, so words are matched one by one, in order.
/// A file that can't be read changes nothing.
List<LyricLineThinModel> addWordTimes(
  List<LyricLineThinModel> lines,
  String lyricsfile,
) {
  final words = _readWords(lyricsfile);
  if (words.isEmpty) return lines;
  var next = 0; // the first word no line has taken
  return [
    for (var index = 0; index < lines.length; index++)
      () {
        final line = lines[index];
        final from = line.startSeconds! - _slackSeconds;
        final until = index + 1 < lines.length
            ? lines[index + 1].startSeconds!
            : double.infinity;
        final tokens = _token
            .allMatches(line.text)
            .where((match) => comparableText(match[0]!).isNotEmpty)
            .toList();
        final starts = <WordStartThinModel>[];
        var cursor = next;
        for (final token in tokens) {
          final wanted = comparableText(token[0]!);
          for (var at = cursor; at < words.length; at++) {
            final word = words[at];
            if (word.seconds < from) continue;
            if (word.seconds > until) break;
            if (word.text != wanted) continue;
            starts.add(
              WordStartThinModel(token.start, word.seconds, word.endSeconds),
            );
            cursor = at + 1;
            break;
          }
        }
        if (starts.isEmpty || starts.length < tokens.length * _enoughShare) {
          return line;
        }
        next = cursor;
        // The line's own time says when it starts, the word times only how the
        // words are spaced: the file can be late by more than a second.
        final lateBy = starts.first.seconds - line.startSeconds!;
        double onTime(double seconds) =>
            ((seconds - lateBy) * 1000).round() / 1000;
        final end = words[cursor - 1].endSeconds;
        return LyricLineThinModel(
          line.text,
          startSeconds: line.startSeconds,
          wordStarts: [
            for (final start in starts)
              WordStartThinModel(
                start.letter,
                onTime(start.seconds),
                start.endSeconds == null ? null : onTime(start.endSeconds!),
              ),
          ],
          endSeconds: end == null ? null : onTime(end),
        );
      }(),
  ];
}

class _TimedWord {
  const _TimedWord(this.text, this.seconds, this.endSeconds);
  final String text;
  final double seconds;
  final double? endSeconds;
}

/// Every timed word of the file. A group's last word ends where the group does.
List<_TimedWord> _readWords(String lyricsfile) {
  final Object? file;
  try {
    file = loadYaml(lyricsfile);
  } on YamlException {
    return const [];
  }
  final words = <_TimedWord>[];
  if (file case {'lines': final YamlList groups}) {
    for (final group in groups) {
      if (group case {'words': final YamlList timed}) {
        final groupEnd = group['end_ms'];
        for (var index = 0; index < timed.length; index++) {
          if (timed[index] case {
            'text': final Object text,
            'start_ms': final num start,
          }) {
            var end = (timed[index] as Map)['end_ms'];
            if (index + 1 == timed.length) end ??= groupEnd;
            words.add(
              _TimedWord(
                comparableText('$text'),
                start / 1000,
                end is num ? end / 1000 : null,
              ),
            );
          }
        }
      }
    }
  }
  return words;
}
