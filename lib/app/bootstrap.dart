import 'dart:io';

import 'package:flutter/material.dart';
import 'package:lune/app/lune_app.dart';
import 'package:lune/app/service_locator.dart';
import 'package:lune/repositories/storage_folder.dart';
import 'package:lune/ui/shared/widgets/window_bar.dart';
import 'package:window_manager/window_manager.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();
  await windowManager.waitUntilReadyToShow(
    WindowOptions(
      // On Linux the runner does this, and keeps the shadow.
      titleBarStyle: Platform.isLinux ? null : TitleBarStyle.hidden,
      windowButtonVisibility: false,
      minimumSize: const Size(380, 560),
    ),
    windowManager.show,
  );
  carryOverOldFolder(defaultDataFolder());
  carryOverOldFolder(defaultStorageFolder());
  setupServiceLocator();
  runApp(
    LuneApp(
      windowBar: (songId, actions) =>
          WindowBar(songId: songId, actions: actions),
    ),
  );
}
