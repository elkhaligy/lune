import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

/// Rounds the window's corners, and squares them when it fills the screen.
class WindowFrame extends StatefulWidget {
  const WindowFrame({super.key, required this.child});
  final Widget child;

  @override
  State<WindowFrame> createState() => _WindowFrameState();
}

class _WindowFrameState extends State<WindowFrame> with WindowListener {
  static const _cornerRadius = 18.0;
  bool _isMaximized = false;

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    super.dispose();
  }

  @override
  void onWindowMaximize() => setState(() => _isMaximized = true);

  @override
  void onWindowUnmaximize() => setState(() => _isMaximized = false);

  @override
  Widget build(BuildContext context) {
    return DragToResizeArea(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_isMaximized ? 0 : _cornerRadius),
        child: widget.child,
      ),
    );
  }
}
