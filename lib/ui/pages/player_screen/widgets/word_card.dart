import 'package:flutter/material.dart';
import 'package:paroles/ui/shared/theme/app_colors.dart';
import 'package:paroles/ui/shared/theme/app_motion.dart';
import 'package:paroles/ui/shared/theme/app_typography.dart';
import 'package:paroles/ui/pages/player_screen/widgets/word_loading.dart';

/// A picked word, its meaning, and whether to keep it.
class WordCard extends StatelessWidget {
  const WordCard({
    super.key,
    required this.word,
    required this.meaning,
    required this.hasFailed,
    required this.isSaved,
    required this.savedCount,
    required this.onSaveToggled,
    required this.onRetry,
  });

  static const width = 230.0;
  static const _meaningSize = 16.0;
  static const _lineHeight = 1.35;

  final String word;
  final String? meaning; // null while it is looked up
  final bool hasFailed;
  final bool isSaved;
  final int savedCount;
  final VoidCallback onSaveToggled;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMotion.slow,
      curve: AppMotion.settle,
      builder: (context, shown, child) => Opacity(
        opacity: shown,
        child: Transform.scale(scale: .94 + .06 * shown, child: child),
      ),
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          width: width,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Text(
                  word,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: display(22),
                ),
                _answer(context),
                // Kept even when empty, so saving the first word moves nothing.
                Text(
                  switch (savedCount) {
                    0 => '',
                    1 => '1 word saved',
                    _ => '$savedCount words saved',
                  },
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textQuiet,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The meaning and its button, which hold their room while the wave or a
  /// failure is shown over it.
  Widget _answer(BuildContext context) {
    final meaning = this.meaning;
    final isReady = meaning != null && !hasFailed;
    final meaningHeight =
        MediaQuery.textScalerOf(context).scale(_meaningSize) * _lineHeight * 2;
    return Stack(
      alignment: Alignment.center,
      children: [
        Visibility(
          visible: isReady,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              SizedBox(
                height: meaningHeight,
                child: Text(
                  meaning ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: _meaningSize,
                    height: _lineHeight,
                    color: AppColors.textSoft,
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: onSaveToggled,
                icon: Icon(
                  isSaved ? Icons.star_rounded : Icons.star_border_rounded,
                  size: 18,
                ),
                label: Text(isSaved ? 'Saved' : 'Save word'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.solid,
                  foregroundColor: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
        if (hasFailed)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Couldn't look this word up",
                style: TextStyle(color: AppColors.textSoft),
              ),
              TextButton(onPressed: onRetry, child: const Text('Try again')),
            ],
          )
        else if (meaning == null)
          const WordLoading(),
      ],
    );
  }
}
