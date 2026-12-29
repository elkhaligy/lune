import 'dart:convert';

import 'package:lune/core/clean_word.dart';
import 'package:lune/core/guard_request.dart';
import 'package:lune/core/result.dart';
import 'package:lune/core/text_script.dart';
import 'package:lune/repositories/export_local_repository.dart';
import 'package:lune/repositories/saved_words_local_repository.dart';
import 'package:lune/repositories/translate_api_repository.dart';
import 'package:lune/services/thin_models/saved_word_thin_model.dart';

const _meaningLanguage = 'en';

/// Looks words up and keeps the ones the reader saves.
class WordService {
  const WordService(
    this._translateApiRepository,
    this._savedWordsLocalRepository,
    this._exportLocalRepository,
  );
  final TranslateApiRepository _translateApiRepository;
  final SavedWordsLocalRepository _savedWordsLocalRepository;
  final ExportLocalRepository _exportLocalRepository;

  /// The word in a piece of a line, or empty when it holds none.
  String buildWord(String token) => cleanWord(token);

  Future<Result<String>> lookUpWord(
    String word, {
    String sourceLanguage = '',
  }) => guardRequest(() async {
    final translation = await _translateApiRepository.translate(
      word,
      _meaningLanguage,
      sourceLanguage: inferWordSourceLanguage(
        word,
        songLanguage: sourceLanguage,
      ),
    );
    return translation.text.trim();
  });

  Future<List<SavedWordThinModel>> loadSavedWords() async {
    final content = await _savedWordsLocalRepository.read();
    if (content == null) return const [];
    try {
      return [
        for (final entry in jsonDecode(content) as List<dynamic>)
          if (entry case {
            'word': final String word,
            'meaning': final String meaning,
          })
            SavedWordThinModel(
              word,
              meaning,
              // Words saved before these were kept have neither.
              line: entry['line'] as String? ?? '',
              song: entry['song'] as String? ?? '',
            ),
      ];
    } on FormatException {
      return const [];
    } on TypeError {
      return const [];
    }
  }

  /// Saves the word, or forgets it if it was saved. Returns what is saved now.
  Future<List<SavedWordThinModel>> toggleSavedWord(
    SavedWordThinModel word,
  ) async {
    final saved = await loadSavedWords();
    return saved.any((other) => other.word == word.word)
        ? forgetWord(word.word)
        : _store([...saved, word]);
  }

  Future<List<SavedWordThinModel>> forgetWord(String word) async {
    final saved = await loadSavedWords();
    return _store([
      for (final other in saved)
        if (other.word != word) other,
    ]);
  }

  /// Writes the words as plain text, and returns where.
  Future<Result<String>> exportWords(List<SavedWordThinModel> words) =>
      guardRequest(
        () => _exportLocalRepository.write(
          'lune-words',
          'txt',
          [for (final word in words) _describe(word)].join('\n'),
        ),
      );

  String _describe(SavedWordThinModel word) => [
    '${word.word} - ${word.meaning}',
    if (word.line.isNotEmpty) '    ${word.line}',
    if (word.song.isNotEmpty) '    ${word.song}',
    '',
  ].join('\n');

  Future<List<SavedWordThinModel>> _store(
    List<SavedWordThinModel> words,
  ) async {
    await _savedWordsLocalRepository.write(
      jsonEncode([
        for (final each in words)
          {
            'word': each.word,
            'meaning': each.meaning,
            'line': each.line,
            'song': each.song,
          },
      ]),
    );
    return words;
  }
}
