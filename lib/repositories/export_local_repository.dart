import 'dart:io';

import 'package:path/path.dart' as path;

/// Files for the reader to open. Never writes over one that is there.
class ExportLocalRepository {
  const ExportLocalRepository(this._folder);
  final Directory _folder;

  /// Returns where it was written. Throws when it can't be.
  Future<String> write(String name, String extension, String content) async {
    await _folder.create(recursive: true);
    var file = File(path.join(_folder.path, '$name.$extension'));
    for (var number = 2; file.existsSync(); number++) {
      file = File(path.join(_folder.path, '$name ($number).$extension'));
    }
    await file.writeAsString(content);
    return file.path;
  }
}
