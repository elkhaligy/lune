import 'dart:io';

import 'package:path/path.dart' as path;

/// Where what the reader made themselves is kept: unlike the cache, it must
/// not be cleared away.
Directory defaultDataFolder() {
  final environment = Platform.environment;
  final home = environment['HOME'] ?? environment['USERPROFILE'] ?? '.';
  final base = Platform.isWindows
      ? environment['APPDATA'] ?? home
      : Platform.isMacOS
      ? path.join(home, 'Library', 'Application Support')
      : environment['XDG_DATA_HOME'] ?? path.join(home, '.local', 'share');
  return Directory(path.join(base, 'paroles'));
}

/// Where files made for the reader to open are put.
Directory defaultExportFolder() {
  final environment = Platform.environment;
  final home = environment['HOME'] ?? environment['USERPROFILE'] ?? '.';
  return Directory(path.join(home, 'Downloads'));
}

Directory defaultStorageFolder() {
  final environment = Platform.environment;
  final home = environment['HOME'] ?? environment['USERPROFILE'] ?? '.';
  final base = Platform.isWindows
      ? environment['LOCALAPPDATA'] ?? home
      : Platform.isMacOS
      ? path.join(home, 'Library', 'Caches')
      : environment['XDG_CACHE_HOME'] ?? path.join(home, '.cache');
  return Directory(path.join(base, 'paroles'));
}
