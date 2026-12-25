import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:paroles/core/logging.dart';

/// Saved lyrics, one file for each track. Never fails.
class LyricsLocalRepository {
  const LyricsLocalRepository(this._folder);
  final Directory _folder;

  Future<String?> read(String trackId) async {
    try {
      return await _fileFor(trackId).readAsString();
    } on IOException {
      return null;
    } on FormatException {
      return null; // damaged
    }
  }

  Future<void> write(String trackId, String content) async {
    final file = _fileFor(trackId);
    try {
      await _folder.create(recursive: true);
      await File('${file.path}.tmp').writeAsString(content);
      await File('${file.path}.tmp').rename(file.path);
    } on IOException catch (error) {
      logWarning('Could not save lyrics: $error');
    }
  }

  File _fileFor(String trackId) {
    final name = trackId
        .replaceAll(RegExp(r'\W+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return File(path.join(_folder.path, '$name.json'));
  }
}
