import 'dart:convert';

import 'package:paroles/core/clean_word.dart';
import 'package:paroles/core/guard_request.dart';
import 'package:paroles/core/result.dart';
import 'package:paroles/repositories/saved_words_local_repository.dart';
import 'package:paroles/repositories/translate_api_repository.dart';
import 'package:paroles/services/thin_models/saved_word_thin_model.dart';

// A single word is too little to guess its language from.
const _wordLanguage = 'fr';
const _meaningLanguage = 'en';

/// Looks words up and keeps the ones the reader saves.
class WordService {
  const WordService(
    this._translateApiRepository,
    this._savedWordsLocalRepository,
  );
  final TranslateApiRepository _translateApiRepository;
  final SavedWordsLocalRepository _savedWordsLocalRepository;

  /// The word in a piece of a line, or empty when it holds none.
  String buildWord(String token) => cleanWord(token);

  Future<Result<String>> lookUpWord(String word) => guardRequest(() async {
    final translation = await _translateApiRepository.translate(
      word,
      _meaningLanguage,
      sourceLanguage: _wordLanguage,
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
            SavedWordThinModel(word, meaning),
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
    final changed = saved.any((other) => other.word == word.word)
        ? [
            for (final other in saved)
              if (other.word != word.word) other,
          ]
        : [...saved, word];
    await _savedWordsLocalRepository.write(
      jsonEncode([
        for (final each in changed)
          {'word': each.word, 'meaning': each.meaning},
      ]),
    );
    return changed;
  }
}
