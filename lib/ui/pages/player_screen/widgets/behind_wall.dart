import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:paroles/ui/shared/theme/app_motion.dart';

const _blur = 5.0;
const _dimmed = .5;
// Fully opaque a third of the way out, so it is seen leaving the button.
const _appearsBy = 3.0;

/// Shows a popup, [wall], growing out of [origin] over [child], which blurs
/// and dims behind it.
class BehindWall extends StatelessWidget {
  const BehindWall({
    super.key,
    required this.isOpen,
    required this.wall,
    required this.origin,
    required this.child,
  });

  final bool isOpen;
  final Widget wall;

  /// The point the popup grows out of, from the top right.
  final Offset origin;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: isOpen ? 1 : 0),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMotion.line,
      curve: AppMotion.settle,
      child: child,
      builder: (context, open, child) {
        final sigma = _blur * open;
        return Stack(
          fit: StackFit.expand,
          // The neck reaches up into the title bar.
          clipBehavior: Clip.none,
          children: [
            ExcludeFocus(
              excluding: isOpen,
              child: ImageFiltered(
                enabled: sigma > .05,
                imageFilter: ImageFilter.blur(
                  sigmaX: sigma,
                  sigmaY: sigma,
                  tileMode: TileMode.decal,
                ),
                child: Opacity(opacity: 1 - _dimmed * open, child: child),
              ),
            ),
            if (open > 0)
              IgnorePointer(
                ignoring: !isOpen,
                child: LayoutBuilder(
                  builder: (context, box) => Opacity(
                    opacity: (open * _appearsBy).clamp(0.0, 1.0),
                    child: Transform.scale(
                      scale: open,
                      alignment: Alignment.topLeft,
                      origin: Offset(box.maxWidth - origin.dx, origin.dy),
                      child: wall,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
