import 'package:flutter/material.dart';
import 'package:paroles/ui/shared/theme/app_colors.dart';
import 'package:paroles/ui/shared/theme/app_motion.dart';

const _barHeights = [6.0, 12.0, 8.0];

/// Marks a song whose every word is timed. Keeps its height when hidden, so
/// nothing below it moves.
class WordSyncBadge extends StatelessWidget {
  const WordSyncBadge({super.key, required this.isShown});
  final bool isShown;

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.slow;
    return SizedBox(
      height: MediaQuery.textScalerOf(context).scale(11) + 17,
      child: ExcludeSemantics(
        excluding: !isShown,
        child: AnimatedSlide(
          offset: Offset(0, isShown ? 0 : .3),
          duration: duration,
          curve: AppMotion.settle,
          child: AnimatedOpacity(
            opacity: isShown ? 1 : 0,
            duration: duration,
            child: const Center(child: _Badge()),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge();

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'The words light up exactly as they are sung',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.glass,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 2.5,
            children: [
              for (final height in _barHeights)
                Container(
                  width: 3,
                  height: height,
                  decoration: BoxDecoration(
                    color: AppColors.text,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              const SizedBox(width: 4),
              const Text(
                'Word by word',
                style: TextStyle(fontSize: 11, color: AppColors.textSoft),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
