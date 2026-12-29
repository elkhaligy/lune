import 'dart:math';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:lune/core/text_script.dart';
import 'package:lune/ui/shared/theme/app_colors.dart';
import 'package:lune/ui/shared/theme/app_motion.dart';
import 'package:lune/ui/pages/player_screen/widgets/scaled_picture.dart';
import 'package:lune/ui/pages/player_screen/widgets/sung_text.dart';

const _instrumentalSymbol = '♪';
final _still = ValueNotifier(false);

/// One line of lyrics with its translation underneath.
class LyricLineView extends StatefulWidget {
  const LyricLineView({
    super.key,
    required this.text,
    required this.translation,
    required this.distance,
    required this.progress,
    required this.isSung,
    required this.showsTranslation,
    required this.onSelected,
    this.savedWords = const {},
    this.onWordTapped,
    this.isMoving,
  });

  /// Whether the line is on its way to its place.
  final ValueListenable<bool>? isMoving;

  final Set<String> savedWords;
  final void Function(String token, Offset position, bool pausesSong)?
  onWordTapped;

  final String text;
  final String translation;

  /// Lines between this one and the current one. Null when no line is current.
  final int? distance;

  /// How much of the current line has passed, from 0 to 1. Null on other lines.
  final ValueListenable<double>? progress;

  /// Whether the singer is past this line, or the song has no timing.
  final bool isSung;

  final bool showsTranslation;
  final VoidCallback? onSelected;

  @override
  State<LyricLineView> createState() => _LyricLineViewState();
}

class _LyricLineViewState extends State<LyricLineView> {
  bool _isHovered = false;
  @override
  Widget build(BuildContext context) {
    final distance = widget.distance;
    final isCurrent = distance == 0;
    final isClear = isCurrent || _isHovered || distance == null;
    // Lines ahead have unlit letters, which already makes them faint.
    final opacity = isClear
        ? 1.0
        : widget.isSung
        ? max(.3, .72 - distance * .12)
        : max(.55, 1 - distance * .09);
    final blur = isClear ? 0.0 : min(max(distance - 1, 0) * .8, 2.5).toDouble();
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.line;
    final text = widget.text.isEmpty ? _instrumentalSymbol : widget.text;
    final isRtl = isRightToLeftText(text);
    return Semantics(
      button: widget.onSelected != null,
      child: MouseRegion(
        cursor: widget.onSelected == null
            ? MouseCursor.defer
            : SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onSelected,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: AnimatedOpacity(
              opacity: opacity,
              duration: duration,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: blur),
                duration: duration,
                builder: (context, sigma, child) => ImageFiltered(
                  enabled: sigma > .05,
                  imageFilter: ImageFilter.blur(
                    sigmaX: sigma,
                    sigmaY: sigma,
                    tileMode: TileMode.decal,
                  ),
                  child: child,
                ),
                // Scaling only the drawing keeps every other line where it is.
                child: AnimatedScale(
                  // Only the line being sung is large: pointing changes no sizes.
                  scale: isCurrent ? 1 : .86,
                  alignment: isRtl
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  duration: duration == Duration.zero
                      ? duration
                      : AppMotion.wake,
                  curve: AppMotion.waking,
                  child: ValueListenableBuilder(
                    valueListenable: widget.isMoving ?? _still,
                    builder: (context, isMoving, child) => ScaledPicture(
                      isFullSize: isCurrent,
                      isMoving: isMoving,
                      content: (
                        widget.isSung,
                        widget.showsTranslation || _isHovered,
                        widget.translation,
                        widget.savedWords.join(' '),
                      ),
                      child: child!,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SungText(
                          text: text,
                          progress: widget.progress,
                          isSung: widget.isSung,
                          savedWords: widget.savedWords,
                          onWordTapped: widget.onWordTapped,
                          // A click on the line being sung picks a word. Other
                          // lines keep their click for playing from there.
                          tapsWords: isCurrent,
                          onMissedWords: widget.onSelected,
                        ),
                        // A translation can arrive after its line: it makes room
                        // and fades in. One that is there from the start is
                        // simply there.
                        AnimatedSwitcher(
                          duration: duration,
                          switchInCurve: AppMotion.settle,
                          transitionBuilder: (child, arrival) => SizeTransition(
                            sizeFactor: arrival,
                            alignment: isRtl
                                ? Alignment.topRight
                                : Alignment.topLeft,
                            child: FadeTransition(
                              opacity: arrival,
                              child: child,
                            ),
                          ),
                          layoutBuilder: (current, previous) =>
                              Stack(children: [...previous, ?current]),
                          child: widget.translation.isEmpty
                              ? const SizedBox(width: double.infinity)
                              : _translation(isRtl: isRtl),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // One size: it grows with its line, so nothing around it has to move.
  Widget _translation({required bool isRtl}) => SizedBox(
    key: const ValueKey('translation'),
    width: double.infinity,
    child: AnimatedOpacity(
      opacity: widget.showsTranslation || _isHovered ? 1 : 0,
      duration: AppMotion.slow,
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          widget.translation,
          textAlign: isRtl ? TextAlign.right : TextAlign.left,
          textDirection: isRightToLeftText(widget.translation)
              ? TextDirection.rtl
              : TextDirection.ltr,
          style: TextStyle(
            fontSize: 21,
            height: 1.35,
            fontWeight: FontWeight.w500,
            fontVariations: const [FontVariation('wght', 500)],
            color: AppColors.translation,
          ),
        ),
      ),
    ),
  );
}
