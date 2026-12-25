import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lune/repositories/storage_folder.dart';
import 'package:path/path.dart' as path;

void main() {
  test('brings saved words over from the old name, only once', () {
    final base = Directory.systemTemp.createTempSync();
    addTearDown(() => base.deleteSync(recursive: true));
    final old = Directory(path.join(base.path, 'paroles'))..createSync();
    File(path.join(old.path, 'saved_words.json')).writeAsStringSync('[]');
    final folder = Directory(path.join(base.path, 'lune'));

    carryOverOldFolder(folder);
    expect(
      File(path.join(folder.path, 'saved_words.json')).existsSync(),
      isTrue,
    );
    expect(old.existsSync(), isFalse);

    old.createSync();
    carryOverOldFolder(folder);
    expect(old.existsSync(), isTrue);
  });
}
