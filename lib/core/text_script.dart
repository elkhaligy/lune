/// Script and text-direction helpers shared by services and widgets.
library;

final _arabicLetters = RegExp(
  r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]',
);
final _rtlLetters = RegExp(
  r'[\u0590-\u05FF\u0600-\u06FF\u0700-\u074F\u0750-\u077F\u0780-\u07BF\u08A0-\u08FF\uFB1D-\uFDFF\uFE70-\uFEFF]',
);
final _cyrillicLetters = RegExp(r'[\u0400-\u04FF]');
final _latinLetters = RegExp(r'\p{Script=Latin}', unicode: true);
final _anyLetter = RegExp(r'\p{L}', unicode: true);

const _cyrillicLanguages = {
  'be',
  'bg',
  'kk',
  'ky',
  'mk',
  'mn',
  'ru',
  'sr',
  'tg',
  'uk',
};
const _nonLatinLanguages = {
  'ar',
  'be',
  'bg',
  'bn',
  'el',
  'fa',
  'he',
  'hi',
  'iw',
  'ja',
  'ka',
  'kk',
  'ko',
  'ky',
  'mk',
  'mn',
  'ru',
  'sr',
  'tg',
  'th',
  'uk',
  'ur',
  'zh',
  'zh-cn',
  'zh-tw',
};

/// Whether [text] contains Arabic letters.
bool containsArabic(String text) => _arabicLetters.hasMatch(text);

/// Whether [text] contains any letter outside the Latin script (e.g. Arabic, Cyrillic).
bool containsNonLatinLetters(String text) {
  for (final match in _anyLetter.allMatches(text)) {
    if (!_latinLetters.hasMatch(match[0]!)) return true;
  }
  return false;
}

/// Whether [text] reads right-to-left (Arabic, Hebrew, etc.).
bool isRightToLeftText(String text) {
  final rtlCount = _rtlLetters.allMatches(text).length;
  if (rtlCount == 0) return false;
  final totalLetters = _anyLetter.allMatches(text).length;
  final ltrCount = totalLetters - rtlCount;
  return rtlCount >= ltrCount;
}

/// Picks the best Google Translate source language code for a single [word].
///
/// Short Latin words (such as French "feu" or "toi") are often misdetected as
/// English with `auto`, so the song's detected language is used when its script
/// matches the word. Non-Latin words pick their script or `auto` so a French
/// song hint never blocks an Arabic or Cyrillic lookup.
String inferWordSourceLanguage(String word, {String songLanguage = ''}) {
  final normalized = songLanguage.trim().toLowerCase();
  if (containsArabic(word)) {
    return normalized == 'fa' || normalized == 'ur' ? normalized : 'ar';
  }
  if (_cyrillicLetters.hasMatch(word)) {
    return _cyrillicLanguages.contains(normalized) ? normalized : 'auto';
  }
  if (_latinLetters.hasMatch(word) &&
      normalized.isNotEmpty &&
      normalized != 'auto' &&
      normalized != 'en' &&
      !_nonLatinLanguages.contains(normalized)) {
    return normalized;
  }
  return 'auto';
}
