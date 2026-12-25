import '../domain/lyrics.dart';
import '../domain/text_comparison.dart';
import 'ports.dart';

const maxBatchCharacters = 1500;
final _letter = RegExp(r'\p{L}', unicode: true);

/// Lyrics in, the same lyrics with a translation on each line out.
///
/// Lines are sent in batches, so the translator sees each one in context.
class LyricsTranslator {
  const LyricsTranslator(this._textTranslator, this._targetLanguage);
  final TextTranslator _textTranslator;
  final String _targetLanguage;

  /// May throw [ServiceUnavailable].
  Future<Lyrics> translate(Lyrics lyrics) async {
    final texts = [for (final line in lyrics.lines) line.text];
    final translations = List.filled(texts.length, '');
    for (final numbers in _splitIntoBatches(texts)) {
      final batch = [for (final number in numbers) texts[number]];
      final translated = await _translateBatch(batch);
      for (var index = 0; index < numbers.length; index++) {
        final original = texts[numbers[index]];
        if (comparableText(translated[index]) != comparableText(original)) {
          translations[numbers[index]] = translated[index];
        }
      }
    }
    return lyrics.withTranslations(translations);
  }

  /// Returns exactly one translation per text.
  Future<List<String>> _translateBatch(List<String> texts) async {
    final translated = await _textTranslator.translate(
      texts.join('\n'),
      _targetLanguage,
    );
    if (translated.sourceLanguage == _targetLanguage) {
      return List.filled(texts.length, '');
    }
    final lines = [for (final line in translated.text.split('\n')) line.trim()];
    if (lines.length == texts.length) return lines;
    if (texts.length == 1) return [lines.join(' ')];
    // The translator merged or split lines. Smaller batches bring them back in step.
    final middle = texts.length ~/ 2;
    return [
      ...await _translateBatch(texts.sublist(0, middle)),
      ...await _translateBatch(texts.sublist(middle)),
    ];
  }

  Iterable<List<int>> _splitIntoBatches(List<String> texts) sync* {
    var batch = <int>[];
    var characters = 0;
    for (var number = 0; number < texts.length; number++) {
      final text = texts[number];
      if (!_letter.hasMatch(text)) continue;
      if (batch.isNotEmpty && characters + text.length > maxBatchCharacters) {
        yield batch;
        batch = [];
        characters = 0;
      }
      batch.add(number);
      characters += text.length + 1; // the line break
    }
    if (batch.isNotEmpty) yield batch;
  }
}
