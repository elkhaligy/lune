import 'dart:math';

import 'package:flutter/material.dart';

import 'package:paroles/ui/shared/theme/app_colors.dart';
import 'package:paroles/ui/shared/theme/app_motion.dart';

enum _Kind { minimize, maximize, close }

/// Three little records in a glass capsule, whose symbols show as the pointer nears.
class WindowButtons extends StatefulWidget {
  const WindowButtons({
    super.key,
    required this.onMinimize,
    required this.onMaximize,
    required this.onClose,
  });

  final VoidCallback onMinimize;
  final VoidCallback onMaximize;
  final VoidCallback onClose;

  @override
  State<WindowButtons> createState() => _WindowButtonsState();
}

class _WindowButtonsState extends State<WindowButtons> {
  bool _isOpen = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isOpen = true),
      onExit: (_) => setState(() => _isOpen = false),
      child: AnimatedContainer(
        duration: AppMotion.slow,
        curve: AppMotion.settle,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: _isOpen ? AppColors.glassHovered : AppColors.glass,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _WindowButton(
              _Kind.minimize,
              'Minimize',
              _isOpen,
              widget.onMinimize,
            ),
            _WindowButton(
              _Kind.maximize,
              'Maximize',
              _isOpen,
              widget.onMaximize,
            ),
            _WindowButton(_Kind.close, 'Close', _isOpen, widget.onClose),
          ],
        ),
      ),
    );
  }
}

/// A record that spins under the pointer. Its label carries the symbol.
class _WindowButton extends StatefulWidget {
  const _WindowButton(this.kind, this.name, this.isOpen, this.onPressed);
  final _Kind kind;
  final String name;
  final bool isOpen;
  final VoidCallback onPressed;

  @override
  State<_WindowButton> createState() => _WindowButtonState();
}

class _WindowButtonState extends State<_WindowButton>
    with SingleTickerProviderStateMixin {
  late final _spin = AnimationController(vsync: this, duration: AppMotion.spin);

  bool _isHovered = false;

  void _hover(bool isHovered) {
    setState(() => _isHovered = isHovered);
    if (isHovered && !MediaQuery.disableAnimationsOf(context)) {
      _spin.repeat();
    } else {
      // Finishes its turn, so it never jumps back.
      _spin.animateTo(1, curve: AppMotion.easeOut);
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final icon = switch (widget.kind) {
      _Kind.minimize => Icons.remove_rounded,
      _Kind.maximize => Icons.open_in_full_rounded,
      _Kind.close => Icons.close_rounded,
    };
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.slow;
    return Semantics(
      button: true,
      label: widget.name,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => _hover(true),
        onExit: (_) => _hover(false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onPressed,
          child: SizedBox(
            width: 34,
            height: 36,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: widget.isOpen ? 1 : 0),
              duration: duration,
              curve: AppMotion.settle,
              builder: (context, open, _) => Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: Size.square(22 + 6 * open),
                    painter: _RecordPainter(open, _isHovered, _spin),
                  ),
                  Transform.scale(
                    scale: open,
                    child: Icon(
                      icon,
                      size: widget.kind == _Kind.maximize ? 10 : 13,
                      color: Color.lerp(
                        AppColors.solid,
                        AppColors.ink,
                        _isHovered ? 1 : 0,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A record drawn in see-through white, like the rest of the window. Under the
/// pointer its label turns solid, as the play button is.
class _RecordPainter extends CustomPainter {
  _RecordPainter(this.open, this.isHovered, this.spin) : super(repaint: spin);
  final double open;
  final bool isHovered;
  final Animation<double> spin;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final radius = size.width / 2;
    final label = radius * (.3 + (isHovered ? .42 : .28) * open);
    canvas.drawCircle(centre, radius, Paint()..color = AppColors.faint);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round
      ..color = AppColors.track;
    canvas.drawCircle(centre, radius - .5, line);
    // Light caught on the grooves, which shows the record turning.
    final groove = Rect.fromCircle(
      center: centre,
      radius: (radius + label) / 2,
    );
    final turn = spin.value * 2 * pi;
    line.color = AppColors.gleam;
    canvas.drawArc(groove, turn - 2.4, 1, false, line);
    canvas.drawArc(groove, turn + .7, 1, false, line);
    canvas.drawCircle(
      centre,
      label,
      Paint()
        ..color = AppColors.solid.withValues(
          alpha: isHovered
              ? 1
              : .7 - .5 * open, // a dot at rest, a seat for the symbol after
        ),
    );
  }

  @override
  bool shouldRepaint(_RecordPainter old) =>
      old.open != open || old.isHovered != isHovered;
}
