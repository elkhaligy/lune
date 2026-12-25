import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as path;
import 'package:paroles/core/logging.dart';

/// Downloaded covers, one file each. Never fails.
class CoverLocalRepository {
  const CoverLocalRepository(this._folder);
  final Directory _folder;

  Future<Uint8List?> read(String coverUrl) async {
    try {
      return await _fileFor(coverUrl).readAsBytes();
    } on IOException {
      return null;
    }
  }

  Future<void> write(String coverUrl, Uint8List bytes) async {
    final file = _fileFor(coverUrl);
    try {
      await _folder.create(recursive: true);
      await File('${file.path}.tmp').writeAsBytes(bytes);
      await File('${file.path}.tmp').rename(file.path);
    } on IOException catch (error) {
      logWarning('Could not save cover: $error');
    }
  }

  File _fileFor(String coverUrl) =>
      File(path.join(_folder.path, '${sha256.convert(utf8.encode(coverUrl))}'));
}
