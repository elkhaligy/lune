import 'dart:convert';

import 'package:lune/services/thin_models/lyric_line_thin_model.dart';
import 'package:lune/services/thin_models/lyrics_thin_model.dart';
import 'package:lune/services/thin_models/word_start_thin_model.dart';

// Raise it when the saved form changes: older files are downloaded again.
const _version = 4;

String encodeLyrics(LyricsThinModel lyrics) => jsonEncode({
  'version': _version,
  'isTranslated': lyrics.isTranslated,
  'language': lyrics.language,
  'lines': [
    for (final line in lyrics.lines)
      {
        'text': line.text,
        'start': line.startSeconds,
        'translation': line.translation,
        'end': line.endSeconds,
        'words': [
          for (final word in line.wordStarts)
            [word.letter, word.seconds, word.endSeconds],
        ],
      },
  ],
});

/// Null for a file that is damaged or older.
LyricsThinModel? decodeLyrics(String content) {
  try {
    final stored = jsonDecode(content) as Map<String, dynamic>;
    if (stored['version'] != _version) return null;
    final lines = [
      for (final line in stored['lines'] as List<dynamic>)
        _decodeLine(line as Map<String, dynamic>),
    ];
    return LyricsThinModel(
      lines,
      isTimed: lines.isNotEmpty && lines.first.startSeconds != null,
      isTranslated: stored['isTranslated'] as bool,
      language: stored['language'] as String? ?? '',
    );
  } on FormatException {
    return null;
  } on TypeError {
    return null;
  }
}

LyricLineThinModel _decodeLine(Map<String, dynamic> line) => LyricLineThinModel(
  line['text'] as String,
  startSeconds: (line['start'] as num?)?.toDouble(),
  translation: line['translation'] as String,
  endSeconds: (line['end'] as num?)?.toDouble(),
  wordStarts: [
    for (final word in (line['words'] as List<dynamic>).cast<List<dynamic>>())
      WordStartThinModel(
        word[0] as int,
        (word[1] as num).toDouble(),
        (word[2] as num?)?.toDouble(),
      ),
  ],
);
