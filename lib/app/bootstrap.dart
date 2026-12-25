import 'dart:io';

import 'package:flutter/material.dart';
import 'package:paroles/app/paroles_app.dart';
import 'package:paroles/app/service_locator.dart';
import 'package:paroles/ui/shared/widgets/window_bar.dart';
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
  setupServiceLocator();
  runApp(
    ParolesApp(
      windowBar: (songId, actions) =>
          WindowBar(songId: songId, actions: actions),
    ),
  );
}
