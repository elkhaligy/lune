import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

import 'package:paroles/ui/shared/widgets/brand_mark.dart';
import 'package:paroles/ui/shared/widgets/window_buttons.dart';

/// The app's own title bar: drag it to move, double click it to maximize.
class WindowBar extends StatelessWidget {
  const WindowBar({super.key, this.songId});

  /// The moon in the logo turns when this changes.
  final String? songId;

  Future<void> _toggleMaximized() async => await windowManager.isMaximized()
      ? windowManager.unmaximize()
      : windowManager.maximize();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          Expanded(
            child: DragToMoveArea(
              child: SizedBox.expand(
                child: Padding(
                  padding: const EdgeInsets.only(left: 22),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: BrandMark(songId: songId),
                  ),
                ),
              ),
            ),
          ),
          WindowButtons(
            onMinimize: windowManager.minimize,
            onMaximize: _toggleMaximized,
            onClose: windowManager.close,
          ),
          const SizedBox(width: 12),
        ],
      ),
    );
  }
}
