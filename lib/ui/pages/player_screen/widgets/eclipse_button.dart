import 'package:flutter/material.dart';

import 'package:lune/ui/shared/theme/app_colors.dart';
import 'package:lune/ui/shared/theme/app_motion.dart';

const _diameter = 68.0;
const _symbolSize = 36.0;
const _haloBlur = 9.0;
// Where the shadow rests, in diameters from the middle of the moon.
const _gone = Offset(-1.08, 0);
const _crescent = Offset(.13, -.05);

/// Play or pause, drawn as the logo's moon: full and glowing while the song
/// plays, eclipsed to a crescent while it is paused.
class EclipseButton extends StatefulWidget {
  const EclipseButton({
    super.key,
    required this.isPlaying,
    required this.onPressed,
    required this.sweep,
    required this.sweepDirection,
  });

  final bool isPlaying;
  final VoidCallback onPressed;

  /// From 0 to 1 while the shadow makes one pass, for a skipped song.
  final Animation<double> sweep;
  final int sweepDirection; // 1 to the right, -1 to the left

  @override
  State<EclipseButton> createState() => _EclipseButtonState();
}

class _EclipseButtonState extends State<EclipseButton>
    with SingleTickerProviderStateMixin {
  late final _glow = AnimationController(
    vsync: this,
    duration: AppMotion.moonGlow,
  );

  bool get _isCalm => MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _breathe();
  }

  @override
  void didUpdateWidget(EclipseButton old) {
    super.didUpdateWidget(old);
    if (widget.isPlaying != old.isPlaying) _breathe();
  }

  // A paused moon holds still, and repaints nothing.
  void _breathe() =>
      widget.isPlaying && !_isCalm ? _glow.repeat(reverse: true) : _glow.stop();

  @override
  void dispose() {
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: widget.onPressed,
      padding: EdgeInsets.zero,
      icon: Semantics(
        label: widget.isPlaying ? 'Pause' : 'Play',
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: widget.isPlaying ? 1 : 0),
          duration: _isCalm ? Duration.zero : AppMotion.slow,
          curve: AppMotion.settle,
          builder: (context, playing, _) => RepaintBoundary(
            child: CustomPaint(
              size: const Size.square(_diameter),
              painter: _MoonPainter(
                playing: playing,
                glow: _glow,
                sweep: widget.sweep,
                sweepDirection: widget.sweepDirection,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MoonPainter extends CustomPainter {
  _MoonPainter({
    required this.playing,
    required this.glow,
    required this.sweep,
    required this.sweepDirection,
  }) : super(repaint: Listenable.merge([glow, sweep]));

  final double playing; // 0 paused, 1 playing
  final Animation<double> glow;
  final Animation<double> sweep;
  final int sweepDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final radius = size.width / 2;
    final disc = Path()
      ..addOval(Rect.fromCircle(center: centre, radius: radius));
    final shadeArea = Rect.fromCircle(
      center: centre + _shadeOffset() * size.width,
      radius: radius,
    );
    final breath = AppMotion.breath.transform(glow.value);

    if (playing > 0) {
      canvas.drawCircle(
        centre,
        radius,
        Paint()
          ..color = AppColors.solid.withValues(
            alpha: playing.clamp(0, 1) * (.3 + .4 * breath),
          )
          ..maskFilter = const MaskFilter.blur(BlurStyle.outer, _haloBlur),
      );
    }
    // The shadow takes the moon's own edge, so no pale rim shows around it.
    canvas
      ..saveLayer(Offset.zero & size, Paint())
      ..drawPath(disc, Paint()..color = AppColors.solid)
      ..drawOval(
        shadeArea,
        Paint()
          ..color = AppColors.umbra
          ..blendMode = BlendMode.srcATop,
      )
      ..restore();

    // Dark where the moon is lit, light where the shadow lies.
    _paintSymbols(canvas, size, AppColors.ink);
    canvas
      ..save()
      ..clipPath(Path()..addOval(shadeArea))
      ..clipPath(disc);
    _paintSymbols(canvas, size, AppColors.text);
    canvas.restore();
  }

  /// One symbol grows out of the other. They are glyphs of the icon font, as
  /// shapes drawn by hand get jagged edges on Linux.
  void _paintSymbols(Canvas canvas, Size size, Color color) {
    final share = playing.clamp(0.0, 1.0);
    for (final (icon, shown) in [
      (Icons.play_arrow_rounded, 1 - share),
      (Icons.pause_rounded, share),
    ]) {
      if (shown == 0) continue;
      final glyph = TextPainter(
        text: TextSpan(
          text: String.fromCharCode(icon.codePoint),
          style: TextStyle(
            fontFamily: icon.fontFamily,
            fontSize: _symbolSize * (.6 + .4 * shown),
            color: color.withValues(alpha: shown),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      glyph
        ..paint(
          canvas,
          size.center(Offset.zero) - glyph.size.center(Offset.zero),
        )
        ..dispose();
    }
  }

  /// A sweep carries the shadow off one side and back from the other, to where
  /// it was.
  Offset _shadeOffset() {
    final rest = Offset.lerp(_gone, _crescent, 1 - playing)!;
    if (!sweep.isAnimating) return rest;
    final lap = -_gone.dx * 2;
    final travelled =
        sweepDirection * AppMotion.breath.transform(sweep.value) * lap;
    return Offset((rest.dx + travelled - _gone.dx) % lap + _gone.dx, rest.dy);
  }

  @override
  bool shouldRepaint(_MoonPainter old) =>
      old.playing != playing || old.sweepDirection != sweepDirection;
}
