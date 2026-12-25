/// Estimates how far into a line the singer is.
library;

import 'dart:math';

import 'package:paroles/services/thin_models/lyric_line_thin_model.dart';
import 'package:paroles/services/thin_models/lyrics_thin_model.dart';

const _fastestSecondsPerSyllable = .15;
const _slowestSecondsPerSyllable = .6;
// A breath at a comma, and a held last word, counted in syllables.
const _pauseSyllables = .8;
const _heldSyllables = .5;
// Even a slow line ends a little before the next one starts.
const _longestShareOfLine = .95;

final _word = RegExp(r'\S+');
final _letterOrDigit = RegExp(r'[\p{L}\p{N}]', unicode: true);
final _vowels = RegExp('[aeiouyàâäáéèêëíîïóôöúùûüœæ]+');
final _silentEnding = RegExp(r'[^aeiouyé]es?$');
final _pause = RegExp(r'[,;:.!?…]$');

/// Vowel groups, leaving out the silent "e" that ends many French words.
int countSyllables(String word) {
  final letters = word.toLowerCase().replaceAll(
    RegExp(r'[^\p{L}]', unicode: true),
    '',
  );
  var count = _vowels.allMatches(letters).length;
  if (count > 1 && _silentEnding.hasMatch(letters)) count--;
  return max(count, 1);
}

/// How fast this song is sung: the middle value over its lines, so that
/// instrumental breaks don't count.
double secondsPerSyllable(LyricsThinModel lyrics) {
  if (!lyrics.isTimed) return _slowestSecondsPerSyllable;
  final rates = <double>[];
  for (var index = 0; index + 1 < lyrics.lines.length; index++) {
    final line = lyrics.lines[index];
    if (!_letterOrDigit.hasMatch(line.text)) continue;
    final seconds = lyrics.lines[index + 1].startSeconds! - line.startSeconds!;
    rates.add(
      seconds / _wordsOf(line.text).fold(0.0, (sum, w) => sum + w.weight),
    );
  }
  if (rates.isEmpty) return _slowestSecondsPerSyllable;
  rates.sort();
  return rates[rates.length ~/ 2].clamp(
    _fastestSecondsPerSyllable,
    _slowestSecondsPerSyllable,
  );
}

/// The share of the line's letters already sung, from 0 to 1.
double sungShare(
  LyricLineThinModel line, {
  required double positionSeconds,
  required double lineEndSeconds,
  required double secondsPerSyllable,
}) {
  final words = _wordsOf(line.text);
  if (words.isEmpty) return 1;
  final start = line.startSeconds!;
  final length = line.text.length;

  if (line.wordStarts.isNotEmpty) {
    final starts = line.wordStarts;
    var index = starts.lastIndexWhere((w) => w.seconds <= positionSeconds);
    if (index < 0) return 0;
    final from = starts[index];
    final isLast = index + 1 == starts.length;
    final to = isLast ? length : starts[index + 1].letter;
    // Without its own end, a word lasts until the next, the last until the
    // line ends.
    final until =
        from.endSeconds ??
        (isLast
            ? line.endSeconds ??
                  min(from.seconds + secondsPerSyllable * 2, lineEndSeconds)
            : starts[index + 1].seconds);
    final part = until > from.seconds
        ? ((positionSeconds - from.seconds) / (until - from.seconds)).clamp(
            0,
            1,
          )
        : 1;
    return (from.letter + (to - from.letter) * part) / length;
  }

  final total = words.fold(0.0, (sum, word) => sum + word.weight);
  final sungSeconds = min(
    total * secondsPerSyllable,
    (lineEndSeconds - start) * _longestShareOfLine,
  );
  if (sungSeconds <= 0) return 1;
  var spent = (positionSeconds - start) / sungSeconds * total;
  if (spent <= 0) return 0;
  for (final word in words) {
    if (spent < word.syllables) {
      final part = spent / word.syllables;
      return (word.start + (word.end - word.start) * part) / length;
    }
    // The voice rests on the word it finished until the pause is over.
    if (spent < word.weight) return word.end / length;
    spent -= word.weight;
  }
  return 1;
}

class _Word {
  const _Word(this.start, this.end, this.syllables, this.weight);
  final int start;
  final int end;
  final double syllables;
  final double weight; // syllables and the pause after them
}

List<_Word> _wordsOf(String text) {
  final matches = [
    for (final match in _word.allMatches(text))
      if (_letterOrDigit.hasMatch(match[0]!)) match,
  ];
  return [
    for (var index = 0; index < matches.length; index++)
      () {
        final match = matches[index];
        final isLast = index + 1 == matches.length;
        final syllables =
            countSyllables(match[0]!) + (isLast ? _heldSyllables : 0.0);
        final pause = !isLast && _pause.hasMatch(match[0]!)
            ? _pauseSyllables
            : 0;
        return _Word(match.start, match.end, syllables, syllables + pause);
      }(),
  ];
}
