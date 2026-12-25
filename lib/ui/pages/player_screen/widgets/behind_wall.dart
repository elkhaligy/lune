import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:paroles/ui/shared/theme/app_motion.dart';

const _blur = 8.0;
const _steppedBack = .95;
const _comingFrom = 1.05;

/// Shows [wall] over [child]: the one under steps back and blurs as the wall
/// comes forward.
class BehindWall extends StatelessWidget {
  const BehindWall({
    super.key,
    required this.isOpen,
    required this.wall,
    required this.child,
  });

  final bool isOpen;
  final Widget wall;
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
          children: [
            ExcludeFocus(
              excluding: isOpen,
              child: IgnorePointer(
                ignoring: isOpen,
                child: Transform.scale(
                  scale: 1 - (1 - _steppedBack) * open,
                  child: ImageFiltered(
                    enabled: sigma > .05,
                    imageFilter: ImageFilter.blur(
                      sigmaX: sigma,
                      sigmaY: sigma,
                      tileMode: TileMode.decal,
                    ),
                    child: Opacity(opacity: 1 - .8 * open, child: child),
                  ),
                ),
              ),
            ),
            if (open > 0)
              IgnorePointer(
                ignoring: !isOpen,
                child: Opacity(
                  opacity: open.clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: _comingFrom - (_comingFrom - 1) * open,
                    child: wall,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
