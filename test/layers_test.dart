// Dependencies point inward. If this fails, fix the code, don't loosen the test.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;

/// Each folder of lib, and the folders it may import besides itself.
const allowed = {
  'domain': <String>{},
  'services': {'domain'},
  'blocs': {'services', 'domain'},
  'repositories': {'services', 'domain'},
  'ui': {'blocs', 'domain'},
};

/// What the inner folders must never use: the screen, the disk and the network.
const outsideOnly = {
  'package:flutter/',
  'package:http/',
  'package:dbus/',
  'dart:io',
  'dart:ui',
};

void main() {
  for (final MapEntry(key: layer, value: inner) in allowed.entries) {
    test('$layer imports only what it may', () {
      final files = Directory(path.join('lib', layer))
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'));
      expect(files, isNotEmpty);
      for (final file in files) {
        for (final match in RegExp(
          r"^import '([^']+)'",
          multiLine: true,
        ).allMatches(file.readAsStringSync())) {
          final imported = match[1]!;
          if (!imported.contains(':')) {
            final target = path.split(
              path.relative(
                path.normalize(path.join(file.parent.path, imported)),
                from: 'lib',
              ),
            );
            expect(
              {layer, ...inner},
              contains(target.first),
              reason: '${file.path} imports $imported',
            );
          } else if (const {'domain', 'services'}.contains(layer)) {
            expect(
              outsideOnly.any(imported.startsWith),
              isFalse,
              reason: '${file.path} imports $imported',
            );
          }
        }
      }
    });
  }
}
