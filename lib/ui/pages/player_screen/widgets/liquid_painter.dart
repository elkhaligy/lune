import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/animation.dart';

import 'package:flutter/rendering.dart';

const _baseAlpha = .33;
const _blobAlpha = .67;
// In window widths.
const _radius = .42;
const _swell = .08;

/// Fields of the cover's colours, each drifting on its own path.
class LiquidPainter extends CustomPainter {
  LiquidPainter({
    required this.colors,
    required this.drift,
    required this.grain,
  }) : super(repaint: drift);

  final List<Color> colors;

  /// From 0 to 1, over and over.
  final Animation<double> drift;
  final ui.Image? grain;

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    canvas.drawRect(
      area,
      Paint()..color = colors[1].withValues(alpha: _baseAlpha),
    );
    final turn = drift.value * 2 * pi;
    for (var index = 0; index < colors.length; index++) {
      // Whole numbers of turns, so the paths meet their start without a jump.
      final across = sin(turn * (1 + index % 2) + index * 1.9);
      final down = cos(turn * (1 + (index + 1) % 3) + index * 2.7);
      final centre = Offset(
        size.width * (.5 + .42 * across),
        size.height * (.5 + .45 * down),
      );
      final radius =
          size.longestSide * (_radius + _swell * sin(turn * 2 + index));
      canvas.drawRect(
        area,
        Paint()
          // Lights added to each other, never a muddy mix.
          ..blendMode = BlendMode.screen
          ..shader = ui.Gradient.radial(
            centre,
            radius,
            [
              colors[index].withValues(alpha: _blobAlpha),
              colors[index].withValues(alpha: _blobAlpha * .45),
              colors[index].withValues(alpha: 0),
            ],
            const [0, .5, 1],
          ),
      );
    }
    final grain = this.grain;
    if (grain == null) return;
    // Specks finer than the eye follows break up the bands of a soft gradient.
    canvas.drawRect(
      area,
      Paint()
        ..shader = ImageShader(
          grain,
          TileMode.repeated,
          TileMode.repeated,
          Float64List.fromList([
            1, 0, 0, 0, //
            0, 1, 0, 0, //
            0, 0, 1, 0, //
            0, 0, 0, 1,
          ]),
        ),
    );
  }

  @override
  bool shouldRepaint(LiquidPainter old) =>
      old.colors != colors || old.grain != grain;
}
