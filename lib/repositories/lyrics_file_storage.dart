import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;

import '../domain/lyrics.dart';
import '../domain/track.dart';
import '../services/ports.dart';

/// LyricsStorage that keeps one JSON file per track.
class LyricsFileStorage implements LyricsStorage {
  const LyricsFileStorage(this._folder);
  static const _version = 2;
  final Directory _folder;

  @override
  Future<Lyrics?> load(Track track) async {
    try {
      final stored = jsonDecode(await _fileFor(track).readAsString());
      // Lyrics saved without word times are downloaded again.
      if (stored['version'] != _version) return null;
      return Lyrics([
        for (final line in stored['lines'] as List)
          LyricLine(
            line['text'] as String,
            startSeconds: (line['start'] as num?)?.toDouble(),
            translation: line['translation'] as String,
            endSeconds: (line['end'] as num?)?.toDouble(),
            wordStarts: [
              for (final word in line['words'] as List? ?? const [])
                WordStart(
                  word[0] as int,
                  (word[1] as num).toDouble(),
                  (word[2] as num?)?.toDouble(),
                ),
            ],
          ),
      ], isTranslated: stored['isTranslated'] as bool);
    } on Object {
      return null; // missing or damaged: it is downloaded again
    }
  }

  @override
  Future<void> save(Track track, Lyrics lyrics) async {
    final file = _fileFor(track);
    try {
      await _folder.create(recursive: true);
      final unfinished = File('${file.path}.tmp');
      await unfinished.writeAsString(
        jsonEncode({
          'version': _version,
          'isTranslated': lyrics.isTranslated,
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
        }),
      );
      await unfinished.rename(file.path);
    } on IOException catch (error) {
      debugPrint('Could not save lyrics: $error');
    }
  }

  File _fileFor(Track track) {
    final name = track.id
        .replaceAll(RegExp(r'\W+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return File(path.join(_folder.path, '$name.json'));
  }
}
