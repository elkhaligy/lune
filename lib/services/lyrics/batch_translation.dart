import 'package:lune/core/text_script.dart';
import 'package:lune/repositories/responses/translation_response.dart';
import 'package:lune/services/lyrics/text_comparison.dart';

const _maxBatchCharacters = 1500;
final _letter = RegExp(r'\p{L}', unicode: true);

typedef Translate = Future<TranslationResponse> Function(
  String text, {
  String sourceLanguage,
});

/// One translation for each text (empty where it needs none), plus the song's
/// dominant detected source language (empty when already in [targetLanguage]).
///
/// Texts are sent in batches so the translator sees each line in context.
/// Mixed-language batches where English dominates still translate any
/// non-Latin lines (such as Arabic or Cyrillic) and, once a song language is
/// detected in another batch, re-check earlier target-language batches.
Future<({List<String> translations, String sourceLanguage})> translateInBatches(
  List<String> texts,
  String targetLanguage,
  Translate translate,
) async {
  final translations = List.filled(texts.length, '');
  final languageWeights = <String, int>{};
  final targetLanguageBatches = <List<int>>[];

  void recordLanguage(String language, int lineCount) {
    final normalized = language.trim().toLowerCase();
    if (normalized.isEmpty ||
        normalized == 'auto' ||
        normalized == targetLanguage) {
      return;
    }
    languageWeights[normalized] =
        (languageWeights[normalized] ?? 0) + lineCount;
  }

  void store(List<int> numbers, List<String> translated) {
    for (var index = 0; index < numbers.length; index++) {
      final original = texts[numbers[index]];
      final candidate = translated[index];
      if (candidate.isNotEmpty &&
          comparableText(candidate) != comparableText(original)) {
        translations[numbers[index]] = candidate;
      }
    }
  }

  for (final numbers in _splitIntoBatches(texts)) {
    final batch = [for (final number in numbers) texts[number]];
    final result = await _translateBatch(
      batch,
      targetLanguage,
      translate,
      sourceLanguage: 'auto',
    );
    if (result.sourceLanguage == targetLanguage) {
      // A mostly-English batch can still hold Arabic or Russian lines: send
      // those on their own so auto-detection sees their script.
      final nonLatinNumbers = [
        for (final number in numbers)
          if (containsNonLatinLetters(texts[number])) number,
      ];
      if (nonLatinNumbers.isNotEmpty) {
        final rescued = await _translateBatch(
          [for (final number in nonLatinNumbers) texts[number]],
          targetLanguage,
          translate,
          sourceLanguage: 'auto',
        );
        recordLanguage(rescued.sourceLanguage, nonLatinNumbers.length);
        store(nonLatinNumbers, rescued.lines);
      }
      if (nonLatinNumbers.length < numbers.length) {
        targetLanguageBatches.add(numbers);
      }
      continue;
    }
    recordLanguage(result.sourceLanguage, numbers.length);
    store(numbers, result.lines);
  }

  final dominantLanguage = _dominantLanguage(languageWeights);

  // If another batch revealed a foreign song language (e.g. French chorus after
  // an English+French verse), retry target-language batches with that hint.
  if (dominantLanguage.isNotEmpty) {
    for (final numbers in targetLanguageBatches) {
      final remaining = [
        for (final number in numbers)
          if (translations[number].isEmpty) number,
      ];
      if (remaining.isEmpty) continue;
      final retried = await _translateBatch(
        [for (final number in remaining) texts[number]],
        targetLanguage,
        translate,
        sourceLanguage: dominantLanguage,
      );
      store(remaining, retried.lines);
    }
  }

  return (translations: translations, sourceLanguage: dominantLanguage);
}

Future<({List<String> lines, String sourceLanguage})> _translateBatch(
  List<String> texts,
  String targetLanguage,
  Translate translate, {
  required String sourceLanguage,
}) async {
  final translated = await translate(
    texts.join('\n'),
    sourceLanguage: sourceLanguage,
  );
  final detected = translated.sourceLanguage.trim().toLowerCase();
  if (sourceLanguage == 'auto' && detected == targetLanguage) {
    return (lines: List.filled(texts.length, ''), sourceLanguage: detected);
  }
  final rawLines = translated.text.replaceAll('\r\n', '\n').trim().split('\n');
  final lines = [for (final line in rawLines) line.trim()];
  if (lines.length == texts.length) {
    return (lines: lines, sourceLanguage: detected);
  }
  if (texts.length == 1) {
    return (
      lines: [lines.where((line) => line.isNotEmpty).join(' ')],
      sourceLanguage: detected,
    );
  }
  // The translator merged or split lines. Smaller batches bring them in step.
  final middle = texts.length ~/ 2;
  final first = await _translateBatch(
    texts.sublist(0, middle),
    targetLanguage,
    translate,
    sourceLanguage: sourceLanguage,
  );
  final second = await _translateBatch(
    texts.sublist(middle),
    targetLanguage,
    translate,
    sourceLanguage: sourceLanguage,
  );
  final pickedLanguage =
      first.sourceLanguage.isNotEmpty && first.sourceLanguage != targetLanguage
      ? first.sourceLanguage
      : second.sourceLanguage;
  return (
    lines: [...first.lines, ...second.lines],
    sourceLanguage: pickedLanguage,
  );
}

String _dominantLanguage(Map<String, int> weights) {
  var best = '';
  var bestWeight = 0;
  for (final MapEntry(:key, :value) in weights.entries) {
    if (value > bestWeight) {
      best = key;
      bestWeight = value;
    }
  }
  return best;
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
