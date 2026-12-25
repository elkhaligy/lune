// Dependencies point inward. If this fails, fix the code, don't loosen the test.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The parts of lib that each part may import, besides its own.
const _allowed = {
  'core': <String>{},
  'repositories': {'core'},
  'services': {'thin_models', 'repositories', 'core'},
  'thin_models': {'core'},
  'blocs': {'services', 'thin_models', 'core'},
  'ui': {'blocs', 'thin_models', 'core'},
};

String _partOf(String file) {
  if (file.contains('/blocs/')) return 'blocs';
  if (file.contains('services/thin_models/')) return 'thin_models';
  return file.split('/').first;
}

void main() {
  final imports = {
    for (final file
        in Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((file) => file.path.endsWith('.dart')))
      file.path.substring('lib/'.length): [
        for (final match in RegExp(
          r"^import '([^']+)'",
          multiLine: true,
        ).allMatches(file.readAsStringSync()))
          match[1]!,
      ],
  };

  for (final MapEntry(key: part, value: inner) in _allowed.entries) {
    test('$part imports only what it may', () {
      final files = imports.keys.where((file) => _partOf(file) == part);
      expect(files, isNotEmpty);
      for (final file in files) {
        for (final imported in imports[file]!) {
          if (!imported.startsWith('package:paroles/')) continue;
          final target = _partOf(imported.substring('package:paroles/'.length));
          // The screen asks the locator for its blocs.
          final isLocator =
              part == 'ui' &&
              imported.endsWith('app/service_locator.dart') &&
              file.endsWith('_screen.dart');
          expect(
            isLocator || target == part || inner.contains(target),
            isTrue,
            reason: '$file imports $imported',
          );
        }
      }
    });
  }

  test('services do not call each other', () {
    for (final file in imports.keys) {
      if (!file.startsWith('services/')) continue;
      expect(
        imports[file]!.where((path) => path.endsWith('_service.dart')),
        isEmpty,
        reason: file,
      );
    }
  });

  test('colours and curves are written only in the theme', () {
    final literal = RegExp(
      r'Color\(0x|\bColors\.(?!transparent)|Curves\.|Cubic\(',
    );
    final screenFiles = imports.keys.where(
      (file) => file.startsWith('ui/') && !file.startsWith('ui/shared/theme/'),
    );
    expect(screenFiles, isNotEmpty);
    for (final file in screenFiles) {
      expect(
        literal.stringMatch(File('lib/$file').readAsStringSync()),
        isNull,
        reason: file,
      );
    }
  });
}
