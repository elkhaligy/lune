/// Estimates how far into a line the singer is.
library;

import 'dart:math';

import 'package:lune/core/text_script.dart';
import 'package:lune/services/singing/voice_curve.dart';
import 'package:lune/services/thin_models/lyric_line_thin_model.dart';
import 'package:lune/services/thin_models/lyrics_thin_model.dart';

const _fastestSecondsPerSyllable = .15;
const _slowestSecondsPerSyllable = .6;
// A breath at a comma, and a held last word, counted in syllables.
const _pauseSyllables = .8;
const _heldSyllables = .5;
// Even a slow line ends a little before the next one starts.
const _longestShareOfLine = .95;
// Nobody sings a syllable faster than this.
const _leastSecondsPerSyllable = .12;
const _leastLineSeconds = .1;
// A shorter silence between words is not worth stopping for.
const _shortestRestSeconds = .1;
// With more of its words faster than that, a line's times are not believed.
const _mostRushedShare = .25;

final _word = RegExp(r'\S+');
final _letterOrDigit = RegExp(r'[\p{L}\p{N}]', unicode: true);
final _latinVowels = RegExp('[aeiouyàâäáéèêëíîïóôöúùûüœæ]+');
final _cyrillicVowels = RegExp('[аеёиоуыэюя]');
final _syllabicChars = RegExp(r'[\u3040-\u30FF\u3400-\u9FFF\uAC00-\uD7AF]');
final _silentEnding = RegExp(r'[^aeiouyé]es?$');
final _pause = RegExp(r'[,;:.!?…،؛؟。、！？]$');

/// Estimates spoken syllables for Latin (leaving out French silent "e"),
/// Cyrillic (vowel letters), CJK/Kana/Hangul (syllabic characters), and other
/// non-Latin scripts such as Arabic or Hebrew (roughly two letters per syllable).
int countSyllables(String word) {
  final letters = word
      .replaceAll('\u0640', '')
      .toLowerCase()
      .replaceAll(RegExp(r'[^\p{L}]', unicode: true), '');
  final syllabicCount = _syllabicChars.allMatches(letters).length;
  if (syllabicCount > 0) return syllabicCount;
  final cyrillicCount = _cyrillicVowels.allMatches(letters).length;
  if (cyrillicCount > 0) return cyrillicCount;
  if (containsNonLatinLetters(letters)) {
    return max((letters.length + 1) ~/ 2, 1);
  }
  var count = _latinVowels.allMatches(letters).length;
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

/// Whether the line has word times that somebody could have sung.
///
/// Some uploads bunch several words into a moment, which would race the fill
/// through the line.
bool hasUsableWordTimes(LyricLineThinModel line) {
  final starts = line.wordStarts;
  var rushed = 0;
  for (var index = 0; index + 1 < starts.length; index++) {
    final syllables = _syllablesOf(
      line.text.substring(starts[index].letter, starts[index + 1].letter),
    );
    final seconds = starts[index + 1].seconds - starts[index].seconds;
    if (seconds < syllables * _leastSecondsPerSyllable) rushed++;
  }
  return starts.isNotEmpty && rushed <= (starts.length - 1) * _mostRushedShare;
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

  if (hasUsableWordTimes(line)) {
    if (positionSeconds < line.wordStarts.first.seconds) return 0;
    final curve = _voiceCurve(line, lineEndSeconds, secondsPerSyllable);
    return curve.letterAt(positionSeconds) / length;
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

/// The curve through a line's word times.
///
/// Some are far too short, 30 ms for a whole word, so each word gets at least
/// a moment per syllable, taken from the words around it.
VoiceCurve _voiceCurve(
  LyricLineThinModel line,
  double lineEndSeconds,
  double secondsPerSyllable,
) {
  final starts = line.wordStarts;
  final letters = [
    0,
    for (final word in starts.skip(1)) word.letter,
    line.text.length,
  ];
  final first = starts.first.seconds;
  // Without its own end, the last word lasts until the line ends.
  final end = max(
    starts.last.endSeconds ??
        line.endSeconds ??
        min(starts.last.seconds + secondsPerSyllable * 2, lineEndSeconds),
    first + _leastLineSeconds,
  );
  final times = [for (final word in starts) word.seconds, end];

  final least = [
    for (var index = 0; index < starts.length; index++)
      _wordsOf(line.text.substring(letters[index], letters[index + 1]))
              .fold(0.0, (sum, word) => sum + word.syllables) *
          _leastSecondsPerSyllable,
  ];
  final needed = least.fold(0.0, (sum, seconds) => sum + seconds);
  final fit = needed > end - first ? (end - first) / needed : 1.0;
  for (var index = 1; index < starts.length; index++) {
    times[index] = max(times[index], times[index - 1] + least[index - 1] * fit);
  }
  for (var index = starts.length - 1; index > 0; index--) {
    times[index] = min(times[index], times[index + 1] - least[index] * fit);
  }

  final seconds = [first];
  final reached = [0.0];
  for (var index = 0; index < starts.length; index++) {
    // The voice rests after a word that ends well before the next starts.
    final ended = starts[index].endSeconds;
    if (ended != null &&
        ended > seconds.last &&
        ended < times[index + 1] - _shortestRestSeconds) {
      seconds.add(ended);
      reached.add(letters[index + 1].toDouble());
    }
    if (times[index + 1] > seconds.last) {
      seconds.add(times[index + 1]);
      reached.add(letters[index + 1].toDouble());
    }
  }
  return VoiceCurve(seconds, reached);
}

double _syllablesOf(String text) =>
    _wordsOf(text).fold(0.0, (sum, word) => sum + word.syllables);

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
