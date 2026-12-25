import 'dart:math';

import 'package:flutter/material.dart';
import 'package:paroles/ui/shared/theme/app_colors.dart';
import 'package:paroles/ui/shared/theme/app_motion.dart';

/// The logo's moon. It glows slowly, and turns once for a new song or when
/// pointed at.
class EclipseMark extends StatefulWidget {
  const EclipseMark({super.key, required this.songId, this.size = 30});

  final String? songId;
  final double size;

  @override
  State<EclipseMark> createState() => _EclipseMarkState();
}

class _EclipseMarkState extends State<EclipseMark>
    with TickerProviderStateMixin {
  late final _turn = AnimationController(
    vsync: this,
    duration: AppMotion.moonTurn,
  );
  late final _glow = AnimationController(
    vsync: this,
    duration: AppMotion.moonGlow,
  );

  bool get _isCalm => MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isCalm ? _glow.stop() : _glow.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(EclipseMark old) {
    super.didUpdateWidget(old);
    if (widget.songId != null && widget.songId != old.songId) _turnOnce();
  }

  void _turnOnce() {
    if (!_isCalm && !_turn.isAnimating) _turn.forward(from: 0);
  }

  @override
  void dispose() {
    _turn.dispose();
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _turnOnce(),
      // Painted apart, so the glow repaints nothing but the moon.
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _EclipsePainter(_turn, _glow),
        ),
      ),
    );
  }
}

/// A disc with a shadow over it, drawn on the grid of the app icon.
class _EclipsePainter extends CustomPainter {
  _EclipsePainter(this.turn, this.glow)
    : super(repaint: Listenable.merge([turn, glow]));
  final Animation<double> turn;
  final Animation<double> glow;

  static const _disc = Offset(68, 60);
  static const _discRadius = 34.0;
  static const _shade = Offset(60, 68);
  static const _shadeRadius = 31.0;
  // The part of the icon's grid that holds the disc.
  static const _view = Rect.fromLTWH(26, 18, 84, 84);
  static const _haloBlur = 9.0;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / _view.width;
    canvas
      ..scale(scale)
      ..translate(-_view.left, -_view.top);
    // The shadow goes once around the disc and ends where it began.
    final angle =
        (_shade - _disc).direction +
        AppMotion.settle.transform(turn.value) * 2 * pi;
    final shade =
        _disc + Offset.fromDirection(angle, (_shade - _disc).distance);
    final breath = AppMotion.breath.transform(glow.value);

    canvas.saveLayer(_view.inflate(_haloBlur * 4), Paint());
    canvas.drawCircle(
      _disc,
      _discRadius,
      Paint()
        ..color = AppColors.solid.withValues(alpha: .15 + .65 * breath)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, _haloBlur),
    );
    canvas.drawCircle(_disc, _discRadius, Paint()..color = AppColors.solid);
    canvas.drawCircle(
      shade,
      _shadeRadius,
      Paint()..blendMode = BlendMode.clear,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_EclipsePainter old) => false;
}
