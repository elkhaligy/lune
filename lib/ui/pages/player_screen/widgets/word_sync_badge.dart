import 'package:flutter/material.dart';
import 'package:lune/core/text_script.dart';
import 'package:lune/ui/shared/theme/app_colors.dart';
import 'package:lune/ui/shared/theme/app_motion.dart';

const _barHeights = [6.0, 12.0, 8.0];

/// Quiet glass metadata capsule under the artist: word-by-word sync and/or
/// the detected language translated to English. Keeps its height when hidden,
/// so nothing below it moves.
class WordSyncBadge extends StatelessWidget {
  const WordSyncBadge({super.key, required this.isShown, this.language = ''});

  final bool isShown;
  final String language;

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.slow;
    final languageName = languageDisplayName(language);
    final isVisible = isShown || languageName.isNotEmpty;
    return SizedBox(
      height: MediaQuery.textScalerOf(context).scale(11) + 17,
      child: ExcludeSemantics(
        excluding: !isVisible,
        child: AnimatedSlide(
          offset: Offset(0, isVisible ? 0 : .3),
          duration: duration,
          curve: AppMotion.settle,
          child: AnimatedOpacity(
            opacity: isVisible ? 1 : 0,
            duration: duration,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: _Badge(isWordTimed: isShown, languageName: languageName),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.isWordTimed, required this.languageName});

  final bool isWordTimed;
  final String languageName;

  String get _tooltip {
    if (isWordTimed && languageName.isNotEmpty) {
      return 'The words light up as they are sung · Detected $languageName, translated to English';
    }
    if (languageName.isNotEmpty) {
      return 'Detected $languageName, translated to English';
    }
    return 'The words light up exactly as they are sung';
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: _tooltip,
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
              if (isWordTimed) ...[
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
              if (isWordTimed && languageName.isNotEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    '·',
                    style: TextStyle(fontSize: 11, color: AppColors.textQuiet),
                  ),
                ),
              if (languageName.isNotEmpty)
                Text(
                  '$languageName → EN',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSoft,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
