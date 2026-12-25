import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:paroles/core/logging.dart';

/// The reader's saved words, in one file. Never fails.
class SavedWordsLocalRepository {
  const SavedWordsLocalRepository(this._folder);
  final Directory _folder;

  File get _file => File(path.join(_folder.path, 'saved_words.json'));

  Future<String?> read() async {
    try {
      return await _file.readAsString();
    } on IOException {
      return null;
    } on FormatException {
      return null; // damaged
    }
  }

  Future<void> write(String content) async {
    try {
      await _folder.create(recursive: true);
      await File('${_file.path}.tmp').writeAsString(content);
      await File('${_file.path}.tmp').rename(_file.path);
    } on IOException catch (error) {
      logWarning('Could not save words: $error');
    }
  }
}
