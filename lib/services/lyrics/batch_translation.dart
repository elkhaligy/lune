import 'package:paroles/repositories/responses/translation_response.dart';
import 'package:paroles/services/lyrics/text_comparison.dart';

const _maxBatchCharacters = 1500;
final _letter = RegExp(r'\p{L}', unicode: true);

typedef Translate = Future<TranslationResponse> Function(String text);

/// One translation for each text, empty where it needs none.
///
/// Texts are sent in batches, so the translator sees each one in context.
Future<List<String>> translateInBatches(
  List<String> texts,
  String targetLanguage,
  Translate translate,
) async {
  final translations = List.filled(texts.length, '');
  for (final numbers in _splitIntoBatches(texts)) {
    final batch = [for (final number in numbers) texts[number]];
    final translated = await _translateBatch(batch, targetLanguage, translate);
    for (var index = 0; index < numbers.length; index++) {
      final original = texts[numbers[index]];
      if (comparableText(translated[index]) != comparableText(original)) {
        translations[numbers[index]] = translated[index];
      }
    }
  }
  return translations;
}

Future<List<String>> _translateBatch(
  List<String> texts,
  String targetLanguage,
  Translate translate,
) async {
  final translated = await translate(texts.join('\n'));
  if (translated.sourceLanguage == targetLanguage) {
    return List.filled(texts.length, '');
  }
  final lines = [for (final line in translated.text.split('\n')) line.trim()];
  if (lines.length == texts.length) return lines;
  if (texts.length == 1) return [lines.join(' ')];
  // The translator merged or split lines. Smaller batches bring them in step.
  final middle = texts.length ~/ 2;
  return [
    ...await _translateBatch(
      texts.sublist(0, middle),
      targetLanguage,
      translate,
    ),
    ...await _translateBatch(texts.sublist(middle), targetLanguage, translate),
  ];
}

Iterable<List<int>> _splitIntoBatches(List<String> texts) sync* {
  var batch = <int>[];
  var characters = 0;
  for (var number = 0; number < texts.length; number++) {
    final text = texts[number];
    if (!_letter.hasMatch(text)) continue;
    if (batch.isNotEmpty && characters + text.length > _maxBatchCharacters) {
      yield batch;
      batch = [];
      characters = 0;
    }
    batch.add(number);
    characters += text.length + 1; // the line break
  }
  if (batch.isNotEmpty) yield batch;
}
