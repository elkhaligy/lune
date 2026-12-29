/// Script, text-direction and language display helpers shared across layers.
library;

final _arabicLetters = RegExp(
  r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]',
);
final _rtlLetters = RegExp(
  r'[\u0590-\u05FF\u0600-\u06FF\u0700-\u074F\u0750-\u077F\u0780-\u07BF\u08A0-\u08FF\uFB1D-\uFDFF\uFE70-\uFEFF]',
);
final _hebrewLetters = RegExp(r'[\u0590-\u05FF]');
final _cyrillicLetters = RegExp(r'[\u0400-\u04FF]');
final _greekLetters = RegExp(r'[\u0370-\u03FF\u1F00-\u1FFF]');
final _hangulLetters = RegExp(r'[\uAC00-\uD7AF\u1100-\u11FF\u3130-\u318F]');
final _kanaLetters = RegExp(r'[\u3040-\u30FF]');
final _hanLetters = RegExp(r'[\u3400-\u4DBF\u4E00-\u9FFF]');
final _devanagariLetters = RegExp(r'[\u0900-\u097F]');
final _thaiLetters = RegExp(r'[\u0E00-\u0E7F]');
final _latinLetters = RegExp(r'\p{Script=Latin}', unicode: true);
final _anyLetter = RegExp(r'\p{L}', unicode: true);

const _arabicScriptLanguages = {
  'ar',
  'ckb',
  'fa',
  'ku',
  'ps',
  'sd',
  'ug',
  'ur',
};
const _hebrewLanguages = {'he', 'iw', 'yi'};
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
const _devanagariLanguages = {'hi', 'mr', 'ne', 'sa'};
const _nonLatinLanguages = {
  ..._arabicScriptLanguages,
  ..._hebrewLanguages,
  ..._cyrillicLanguages,
  ..._devanagariLanguages,
  'am',
  'bn',
  'el',
  'gu',
  'hy',
  'ja',
  'ka',
  'km',
  'kn',
  'ko',
  'lo',
  'ml',
  'my',
  'or',
  'pa',
  'si',
  'ta',
  'te',
  'th',
  'zh',
  'zh-cn',
  'zh-tw',
};

const _languageNames = {
  'af': 'Afrikaans',
  'ar': 'Arabic',
  'az': 'Azerbaijani',
  'be': 'Belarusian',
  'bg': 'Bulgarian',
  'bn': 'Bengali',
  'bs': 'Bosnian',
  'ca': 'Catalan',
  'ckb': 'Kurdish',
  'cs': 'Czech',
  'cy': 'Welsh',
  'da': 'Danish',
  'de': 'German',
  'el': 'Greek',
  'es': 'Spanish',
  'et': 'Estonian',
  'eu': 'Basque',
  'fa': 'Persian',
  'fi': 'Finnish',
  'fil': 'Filipino',
  'fr': 'French',
  'ga': 'Irish',
  'gl': 'Galician',
  'gu': 'Gujarati',
  'he': 'Hebrew',
  'hi': 'Hindi',
  'hr': 'Croatian',
  'hu': 'Hungarian',
  'hy': 'Armenian',
  'id': 'Indonesian',
  'is': 'Icelandic',
  'it': 'Italian',
  'iw': 'Hebrew',
  'ja': 'Japanese',
  'ka': 'Georgian',
  'kk': 'Kazakh',
  'km': 'Khmer',
  'kn': 'Kannada',
  'ko': 'Korean',
  'ku': 'Kurdish',
  'ky': 'Kyrgyz',
  'lt': 'Lithuanian',
  'lv': 'Latvian',
  'mk': 'Macedonian',
  'ml': 'Malayalam',
  'mn': 'Mongolian',
  'mr': 'Marathi',
  'ms': 'Malay',
  'my': 'Burmese',
  'nb': 'Norwegian',
  'ne': 'Nepali',
  'nl': 'Dutch',
  'no': 'Norwegian',
  'pa': 'Punjabi',
  'pl': 'Polish',
  'ps': 'Pashto',
  'pt': 'Portuguese',
  'ro': 'Romanian',
  'ru': 'Russian',
  'si': 'Sinhala',
  'sk': 'Slovak',
  'sl': 'Slovenian',
  'sq': 'Albanian',
  'sr': 'Serbian',
  'sv': 'Swedish',
  'sw': 'Swahili',
  'ta': 'Tamil',
  'te': 'Telugu',
  'th': 'Thai',
  'tl': 'Filipino',
  'tr': 'Turkish',
  'uk': 'Ukrainian',
  'ur': 'Urdu',
  'uz': 'Uzbek',
  'vi': 'Vietnamese',
  'yi': 'Yiddish',
  'zh': 'Chinese',
  'zh-cn': 'Chinese',
  'zh-tw': 'Chinese',
};

/// Whether [text] contains Arabic-script cursive letters (Arabic, Persian, Urdu, etc.).
bool containsArabic(String text) => _arabicLetters.hasMatch(text);

/// Whether [text] contains any letter outside the Latin script (e.g. Arabic, Cyrillic, CJK).
bool containsNonLatinLetters(String text) {
  for (final match in _anyLetter.allMatches(text)) {
    if (!_latinLetters.hasMatch(match[0]!)) return true;
  }
  return false;
}

/// Whether [text] reads right-to-left (Arabic, Persian, Urdu, Hebrew, Syriac, Thaana).
bool isRightToLeftText(String text) {
  final rtlCount = _rtlLetters.allMatches(text).length;
  if (rtlCount == 0) return false;
  final totalLetters = _anyLetter.allMatches(text).length;
  final ltrCount = totalLetters - rtlCount;
  return rtlCount >= ltrCount;
}

/// Human-readable English name for a detected language code, or empty for
/// English/unknown/auto.
String languageDisplayName(String code) {
  final normalized = code.trim().toLowerCase();
  if (normalized.isEmpty || normalized == 'auto' || normalized == 'en') {
    return '';
  }
  final base = normalized.split('-').first;
  return _languageNames[normalized] ??
      _languageNames[base] ??
      normalized.toUpperCase();
}

/// Picks the best Google Translate source language code for a single [word].
///
/// Uses [songLanguage] whenever the word's script matches that language (so
/// short words like French "feu" or Persian/Urdu words aren't misdetected),
/// and falls back to `auto` otherwise—with no hardcoded language assumption.
String inferWordSourceLanguage(String word, {String songLanguage = ''}) {
  final normalized = songLanguage.trim().toLowerCase();
  if (normalized.isEmpty || normalized == 'auto' || normalized == 'en') {
    return 'auto';
  }
  final base = normalized.split('-').first;
  if (_arabicLetters.hasMatch(word)) {
    return _arabicScriptLanguages.contains(normalized) ||
            _arabicScriptLanguages.contains(base)
        ? normalized
        : 'auto';
  }
  if (_hebrewLetters.hasMatch(word)) {
    return _hebrewLanguages.contains(normalized) ? normalized : 'auto';
  }
  if (_cyrillicLetters.hasMatch(word)) {
    return _cyrillicLanguages.contains(normalized) ? normalized : 'auto';
  }
  if (_greekLetters.hasMatch(word)) {
    return base == 'el' ? normalized : 'auto';
  }
  if (_hangulLetters.hasMatch(word)) {
    return base == 'ko' ? normalized : 'auto';
  }
  if (_kanaLetters.hasMatch(word)) {
    return base == 'ja' ? normalized : 'auto';
  }
  if (_hanLetters.hasMatch(word)) {
    return base == 'zh' || base == 'ja' ? normalized : 'auto';
  }
  if (_devanagariLetters.hasMatch(word)) {
    return _devanagariLanguages.contains(base) ? normalized : 'auto';
  }
  if (_thaiLetters.hasMatch(word)) {
    return base == 'th' ? normalized : 'auto';
  }
  if (_latinLetters.hasMatch(word) &&
      !_nonLatinLanguages.contains(normalized) &&
      !_nonLatinLanguages.contains(base)) {
    return normalized;
  }
  return 'auto';
}
