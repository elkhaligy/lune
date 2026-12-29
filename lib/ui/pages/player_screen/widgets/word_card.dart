import 'dart:math';

import 'package:flutter/material.dart';
import 'package:lune/core/text_script.dart';
import 'package:lune/ui/shared/theme/app_colors.dart';
import 'package:lune/ui/shared/theme/app_motion.dart';
import 'package:lune/ui/shared/theme/app_typography.dart';
import 'package:lune/ui/pages/player_screen/widgets/word_loading.dart';

const _wordSize = 22.0;
const _meaningSize = 16.0;
const _lineHeight = 1.35;
const _labelSize = 14.0;
const _buttonPadding = 30.0;
const _spacing = 8.0;

/// A picked word, its meaning, and whether to keep it.
///
/// Its size never changes: what arrives fades into room already kept for it.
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
    required this.onClose,
  });

  static const width = 230.0;

  final String word;
  final String? meaning; // null while it is looked up
  final bool hasFailed;
  final bool isSaved;
  final int savedCount;
  final VoidCallback onSaveToggled;
  final VoidCallback onRetry;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final meaningHeight = scaler.scale(_meaningSize) * _lineHeight * 2;
    final buttonHeight = scaler.scale(_labelSize) + _buttonPadding;
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        width: width,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 10, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _spacing,
            children: [
              _header(context),
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: SizedBox(
                  height: meaningHeight + _spacing + buttonHeight,
                  child: _Fade(child: _answer(meaningHeight, buttonHeight)),
                ),
              ),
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
    );
  }

  Widget _header(BuildContext context) {
    final isRtl = isRightToLeftText(word);
    return SizedBox(
      // Room for the word and the button, at any text size.
      height: max(32, MediaQuery.textScalerOf(context).scale(_wordSize) * 1.4),
      child: Row(
        children: [
          Expanded(
            child: _Fade(
              child: Align(
                key: ValueKey(word),
                alignment: Alignment.centerLeft,
                child: Text(
                  word,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
                  style: display(_wordSize, text: word),
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: onClose,
            tooltip: 'Close',
            icon: const Icon(Icons.close_rounded, size: 18),
            style: IconButton.styleFrom(
              foregroundColor: AppColors.textQuiet,
              fixedSize: const Size.square(32),
              minimumSize: const Size.square(32),
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }

  /// The wave, the failure or the meaning, one at a time.
  Widget _answer(double meaningHeight, double buttonHeight) {
    final meaning = this.meaning;
    if (hasFailed) {
      return Column(
        key: const ValueKey('failed'),
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "Couldn't look this word up",
            style: TextStyle(color: AppColors.textSoft),
          ),
          TextButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      );
    }
    if (meaning == null) {
      return const Center(key: ValueKey('loading'), child: WordLoading());
    }
    return Column(
      key: ValueKey(meaning),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _spacing,
      children: [
        SizedBox(
          height: meaningHeight,
          child: Text(
            meaning,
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
            fixedSize: Size.fromHeight(buttonHeight),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
      ],
    );
  }
}

/// The old content leaves before the new rises into its place.
class _Fade extends StatelessWidget {
  const _Fade({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMotion.line,
      switchInCurve: AppMotion.afterLeaving,
      switchOutCurve: AppMotion.afterLeaving,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, .12),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      layoutBuilder: (current, previous) =>
          Stack(fit: StackFit.expand, children: [...previous, ?current]),
      child: child,
    );
  }
}
