import 'dart:io';

import 'package:path/path.dart' as path;

Directory defaultStorageFolder() {
  final environment = Platform.environment;
  final home = environment['HOME'] ?? environment['USERPROFILE'] ?? '.';
  final base = Platform.isWindows
      ? environment['LOCALAPPDATA'] ?? home
      : Platform.isMacOS
      ? path.join(home, 'Library', 'Caches')
      : environment['XDG_CACHE_HOME'] ?? path.join(home, '.cache');
  return Directory(path.join(base, 'paroles-flutter'));
}
