import 'package:flutter/material.dart';

import 'package:paroles/ui/shared/theme/app_colors.dart';
import 'package:paroles/ui/shared/theme/app_motion.dart';

/// Offers to go back to the line being sung, once the reader has scrolled away.
class SyncButton extends StatelessWidget {
  const SyncButton({super.key, required this.isShown, required this.onPressed});
  final bool isShown;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.slow;
    return IgnorePointer(
      ignoring: !isShown,
      child: ExcludeSemantics(
        excluding: !isShown,
        child: AnimatedSlide(
          offset: Offset(0, isShown ? 0 : .6),
          duration: duration,
          curve: AppMotion.settle,
          child: AnimatedOpacity(
            opacity: isShown ? 1 : 0,
            duration: duration,
            child: FilledButton.icon(
              onPressed: onPressed,
              icon: const Icon(Icons.sync_rounded, size: 18),
              label: const Text('Sync'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.solid,
                foregroundColor: AppColors.ink,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 16,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
