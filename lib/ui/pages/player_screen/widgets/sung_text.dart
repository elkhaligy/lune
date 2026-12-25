import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:paroles/ui/shared/theme/app_colors.dart';
import 'package:paroles/ui/shared/theme/app_motion.dart';
import 'package:paroles/ui/shared/theme/app_typography.dart';

// Width of the soft edge between sung and unsung, in text sizes.
const _edgePerFontSize = 1.1;
// The glow that travels with the voice.
const _glowRadius = 18.0;
const _glowWidthPerFontSize = 2.8;

/// A line of lyrics that is filled with light, left to right, as it is sung.
///
/// The letters are laid out once and only the light moves, pixel by pixel.
class SungText extends StatelessWidget {
  const SungText({
    super.key,
    required this.text,
    this.progress,
    this.isSung = true,
  });

  final String text;

  /// The share of the letters sung so far. Null on lines not being sung.
  final ValueListenable<double>? progress;

  /// Without [progress]: whether the line is behind the singer or still ahead.
  final bool isSung;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style.merge(display(31));
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);

    Widget paint(double share) => LayoutBuilder(
      builder: (context, box) {
        final painter = _SungPainter(
          text: text,
          style: style,
          scaler: scaler,
          direction: direction,
          maxWidth: box.maxWidth,
          share: share,
        );
        return Semantics(
          label: text,
          child: CustomPaint(size: painter.size, painter: painter),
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
  }) : _unsungText = _layOut(
         text,
         style,
         AppColors.unsung,
         scaler,
         direction,
         maxWidth,
       );

  final String text;
  final TextStyle style;
  final TextScaler scaler;
  final TextDirection direction;
  final double maxWidth;
  final double share;
  final TextPainter _unsungText;

  Size get size => Size(maxWidth, _unsungText.height);

  static TextPainter _layOut(
    String text,
    TextStyle style,
    Color color,
    TextScaler scaler,
    TextDirection direction,
    double maxWidth,
  ) => TextPainter(
    text: TextSpan(
      text: text,
      style: style.copyWith(color: color),
    ),
    textScaler: scaler,
    textDirection: direction,
  )..layout(maxWidth: maxWidth);

  @override
  void paint(Canvas canvas, Size size) {
    _unsungText.paint(canvas, Offset.zero);
    if (share <= 0) return;
    final sung = _layOut(
      text,
      style,
      AppColors.text,
      scaler,
      direction,
      maxWidth,
    );
    if (share >= 1) return sung.paint(canvas, Offset.zero);

    final rows = sung.computeLineMetrics();
    final edge = scaler.scale(style.fontSize!) * _edgePerFontSize;
    // Where the voice is, as if the wrapped rows were laid end to end.
    final letter = share * text.length;
    double flatPosition(int index) {
      final caret = sung.getOffsetForCaret(
        TextPosition(offset: index),
        Rect.zero,
      );
      var before = 0.0;
      for (final row in rows) {
        if (caret.dy < row.baseline) break;
        before += row.width;
      }
      return before + caret.dx;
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
        canvas.saveLayer(area, Paint());
        canvas.clipRect(area);
        sung.paint(canvas, Offset.zero);
        canvas.drawRect(
          area,
          Paint()
            ..blendMode = BlendMode.dstIn
            ..shader = ui.Gradient.linear(
              Offset(from, 0),
              Offset(from + edge, 0),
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
      _paintGlow(canvas, sung, top, voice - before);
      before += row.width;
      top += row.height;
    }
  }

  /// A halo around the letters being sung. It moves with the voice as one
  /// light, so it never swells and shrinks from letter to letter.
  ///
  /// It fades to nothing on every side by itself: nothing may clip it sooner.
  void _paintGlow(Canvas canvas, TextPainter sung, double top, double voice) {
    final row = sung.getLineBoundary(
      sung.getPositionForOffset(Offset(1, top + 1)),
    );
    final fontSize = scaler.scale(style.fontSize!);
    final halfWidth = fontSize * _glowWidthPerFontSize / 2;
    final halfHeight = sung.preferredLineHeight / 2 + _glowRadius * 2;
    final centre = Offset(voice, top + sung.preferredLineHeight / 2);
    final area = Rect.fromCenter(
      center: centre,
      width: halfWidth * 2,
      height: halfHeight * 2,
    );
    if (area.right < 0 || area.left > maxWidth) return;
    // It rises as the line starts and dies away as it ends.
    final strength = (min(share, 1 - share) * 8).clamp(0.0, 1.0);
    // Only this row's letters, so a wrapped line lights one row at a time.
    final glow = _layOut(
      text.substring(row.start, row.end),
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
    glow.paint(canvas, Offset(0, top));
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
      old.text != text ||
      old.style != style ||
      old.scaler != scaler ||
      old.maxWidth != maxWidth;
}
