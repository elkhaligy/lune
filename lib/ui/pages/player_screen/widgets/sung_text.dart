import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:lune/core/clean_word.dart';
import 'package:lune/core/text_script.dart';
import 'package:lune/ui/shared/theme/app_colors.dart';
import 'package:lune/ui/shared/theme/app_motion.dart';
import 'package:lune/ui/shared/theme/app_typography.dart';

// Width of the soft edge between sung and unsung, in text sizes.
const _edgePerFontSize = 1.1;
// The glow that travels with the voice.
const _glowRadius = 18.0;
const _glowWidthPerFontSize = 2.8;

/// A line of lyrics that is filled with light, along its reading direction
/// (left to right or right to left), as it is sung.
///
/// The letters are laid out once and only the light moves, pixel by pixel.
class SungText extends StatelessWidget {
  const SungText({
    super.key,
    required this.text,
    this.progress,
    this.isSung = true,
    this.savedWords = const {},
    this.onWordTapped,
    this.tapsWords = false,
    this.onMissedWords,
  });

  /// Underlined, as the reader saved them.
  final Set<String> savedWords;

  /// A piece of the line was picked: by a right click, or by a click too when
  /// [tapsWords] is set. Only a click asks for the song to wait.
  final void Function(String token, Offset position, bool pausesSong)?
  onWordTapped;
  final bool tapsWords;

  /// A click that [tapsWords] claimed, but that landed on no word.
  final VoidCallback? onMissedWords;

  final String text;

  /// The share of the letters sung so far. Null on lines not being sung.
  final ValueListenable<double>? progress;

  /// Without [progress]: whether the line is behind the singer or still ahead.
  final bool isSung;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style
        .merge(display(31, text: text));
    final scaler = MediaQuery.textScalerOf(context);
    final direction = isRightToLeftText(text)
        ? TextDirection.rtl
        : Directionality.of(context);

    Widget paint(double share) => LayoutBuilder(
      builder: (context, box) {
        final painter = _SungPainter(
          text: text,
          style: style,
          scaler: scaler,
          direction: direction,
          maxWidth: box.maxWidth,
          share: share,
          savedWords: savedWords,
        );
        final onWordTapped = this.onWordTapped;
        bool pick(TapUpDetails details, {required bool pausesSong}) {
          final token = painter.tokenAt(details.localPosition);
          if (token == null) return false;
          onWordTapped!(token, details.globalPosition, pausesSong);
          return true;
        }

        return Semantics(
          label: text,
          child: GestureDetector(
            onTapUp: onWordTapped != null && tapsWords
                ? (details) {
                    if (!pick(details, pausesSong: true)) {
                      onMissedWords?.call();
                    }
                  }
                : null,
            onSecondaryTapUp: onWordTapped == null
                ? null
                : (details) => pick(details, pausesSong: false),
            child: CustomPaint(size: painter.size, painter: painter),
          ),
        );
      },
    );

    if (progress case final progress?) {
      return ValueListenableBuilder(
        valueListenable: progress,
        builder: (context, share, _) => paint(share),
      );
    }
    // A line that is left behind, or returned to, changes softly.
    return TweenAnimationBuilder<double>(
      tween: Tween(end: isSung ? 1 : 0),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMotion.slow,
      curve: AppMotion.settle,
      builder: (context, share, _) => paint(share),
    );
  }
}

class _SungPainter extends CustomPainter {
  _SungPainter({
    required this.text,
    required this.style,
    required this.scaler,
    required this.direction,
    required this.maxWidth,
    required this.share,
    required this.savedWords,
  }) : _unsungText = _layOut(
         text,
         style,
         AppColors.unsung,
         scaler,
         direction,
         maxWidth,
         minWidth: maxWidth,
       );

  final String text;
  final TextStyle style;
  final TextScaler scaler;
  final TextDirection direction;
  final double maxWidth;
  final double share;
  final Set<String> savedWords;
  final TextPainter _unsungText;

  static final _token = RegExp(r'\S+');

  /// The piece of the line under a point, or null between and beside them.
  String? tokenAt(Offset position) {
    for (final match in _token.allMatches(text)) {
      final boxes = _boxesOf(match);
      if (boxes.any((box) => box.toRect().contains(position))) return match[0];
    }
    return null;
  }

  List<TextBox> _boxesOf(Match match) => _unsungText.getBoxesForSelection(
    TextSelection(baseOffset: match.start, extentOffset: match.end),
  );

  void _paintSavedMarks(Canvas canvas) {
    if (savedWords.isEmpty) return;
    final mark = Paint()
      ..color = AppColors.gleam
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (final match in _token.allMatches(text)) {
      if (!savedWords.contains(cleanWord(match[0]!))) continue;
      for (final box in _boxesOf(match)) {
        canvas.drawLine(
          Offset(box.left + 2, box.bottom - 3),
          Offset(box.right - 2, box.bottom - 3),
          mark,
        );
      }
    }
  }

  Size get size => Size(maxWidth, _unsungText.height);

  static TextPainter _layOut(
    String text,
    TextStyle style,
    Color color,
    TextScaler scaler,
    TextDirection direction,
    double maxWidth, {
    double minWidth = 0,
  }) => TextPainter(
    text: TextSpan(
      text: text,
      style: style.copyWith(color: color),
    ),
    textScaler: scaler,
    textDirection: direction,
  )..layout(minWidth: minWidth, maxWidth: maxWidth);

  @override
  void paint(Canvas canvas, Size size) {
    _unsungText.paint(canvas, Offset.zero);
    _paintSavedMarks(canvas);
    if (share <= 0) return;
    final sung = _layOut(
      text,
      style,
      AppColors.text,
      scaler,
      direction,
      maxWidth,
      minWidth: maxWidth,
    );
    if (share >= 1) return sung.paint(canvas, Offset.zero);

    final isRtl = direction == TextDirection.rtl;
    final rows = sung.computeLineMetrics();
    final edge = scaler.scale(style.fontSize!) * _edgePerFontSize;
    // Where the voice is, as if the wrapped rows were laid end to end in
    // reading order (left-to-right for LTR, right-to-left for RTL).
    final letter = share * text.length;
    double flatPosition(int index) {
      final caret = sung.getOffsetForCaret(
        TextPosition(offset: index),
        Rect.zero,
      );
      var before = 0.0;
      for (final row in rows) {
        if (caret.dy < row.baseline) {
          final along = isRtl
              ? row.left + row.width - caret.dx
              : caret.dx - row.left;
          return before + along.clamp(0.0, row.width);
        }
        before += row.width;
      }
      return before;
    }

    final here = flatPosition(letter.floor());
    final next = flatPosition(letter.ceil());
    final voice = here + (next - here) * (letter - letter.floor());

    var before = 0.0;
    var top = 0.0;
    for (final row in rows) {
      final area = Rect.fromLTWH(0, top, maxWidth, row.height);
      // The edge starts wholly before the line and ends wholly after it.
      final from = voice - edge * (1 - share) - before;
      if (from + edge > 0) {
        final rowRight = row.left + row.width;
        final startX = isRtl ? rowRight - from : row.left + from;
        final endX = isRtl ? rowRight - (from + edge) : row.left + from + edge;
        canvas.saveLayer(area, Paint());
        canvas.clipRect(area);
        sung.paint(canvas, Offset.zero);
        canvas.drawRect(
          area,
          Paint()
            ..blendMode = BlendMode.dstIn
            ..shader = ui.Gradient.linear(
              Offset(startX, 0),
              Offset(endX, 0),
              const [
                AppColors.maskShown,
                AppColors.maskEdge,
                AppColors.maskHidden,
              ],
              const [0, .45, 1],
            ),
        );
        canvas.restore();
      }
      before += row.width;
      top += row.height;
    }
    before = 0;
    top = 0;
    for (final row in rows) {
      final voiceX = isRtl
          ? row.left + row.width - (voice - before)
          : row.left + (voice - before);
      _paintGlow(canvas, sung, row, top, voiceX);
      before += row.width;
      top += row.height;
    }
  }

  /// A halo around the letters being sung. It moves with the voice as one
  /// light, so it never swells and shrinks from letter to letter.
  ///
  /// It fades to nothing on every side by itself: nothing may clip it sooner.
  void _paintGlow(
    Canvas canvas,
    TextPainter sung,
    ui.LineMetrics row,
    double top,
    double voiceX,
  ) {
    final boundary = sung.getLineBoundary(
      sung.getPositionForOffset(
        Offset(row.left + row.width / 2, top + row.height / 2),
      ),
    );
    final rowText = text.substring(boundary.start, boundary.end).trim();
    if (rowText.isEmpty) return;
    final fontSize = scaler.scale(style.fontSize!);
    final halfWidth = fontSize * _glowWidthPerFontSize / 2;
    final halfHeight = row.height / 2 + _glowRadius * 2;
    final centre = Offset(voiceX, top + row.height / 2);
    final area = Rect.fromCenter(
      center: centre,
      width: halfWidth * 2,
      height: halfHeight * 2,
    );
    if (area.right < row.left - _glowRadius * 2 ||
        area.left > row.left + row.width + _glowRadius * 2) {
      return;
    }
    // It rises as the line starts and dies away as it ends.
    final strength = (min(share, 1 - share) * 8).clamp(0.0, 1.0);
    // Only this row's letters, so a wrapped line lights one row at a time.
    final glow = _layOut(
      rowText,
      style.copyWith(
        shadows: [const Shadow(color: AppColors.text, blurRadius: _glowRadius)],
      ),
      AppColors.text,
      scaler,
      direction,
      double.infinity,
    );
    canvas.saveLayer(
      area,
      Paint()..color = AppColors.solid.withValues(alpha: strength),
    );
    glow.paint(canvas, Offset(row.left, top));
    // An oval, clear at its rim, which stretches a circle sideways.
    final stretch = halfWidth / halfHeight;
    // Wider than the layer, so that no pixel at its edge stays unmasked.
    canvas.drawRect(
      area.inflate(_glowRadius * 3),
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = ui.Gradient.radial(
          centre,
          halfHeight,
          AppColors.maskGlow,
          const [0, .45, 1],
          TileMode.clamp,
          Float64List.fromList([
            stretch, 0, 0, 0, //
            0, 1, 0, 0, //
            0, 0, 1, 0, //
            centre.dx * (1 - stretch), 0, 0, 1,
          ]),
        ),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SungPainter old) =>
      old.share != share ||
      !setEquals(old.savedWords, savedWords) ||
      old.text != text ||
      old.style != style ||
      old.scaler != scaler ||
      old.direction != direction ||
      old.maxWidth != maxWidth;
}
