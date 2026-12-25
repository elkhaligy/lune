import 'package:flutter/material.dart';
import 'package:lune/ui/pages/player_screen/player_screen.dart';
import 'package:lune/ui/shared/theme/app_theme.dart';
import 'package:lune/ui/shared/widgets/window_frame.dart';

class LuneApp extends StatelessWidget {
  const LuneApp({super.key, this.windowBar});

  /// The title bar, on systems with a window of their own.
  final Widget Function(String? songId, Widget actions)? windowBar;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lune',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      builder: (context, child) =>
          windowBar == null ? child! : WindowFrame(child: child!),
      home: PlayerScreen(windowBar: windowBar),
    );
  }
}
