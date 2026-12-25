import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:paroles/ui/shared/theme/app_colors.dart';
import 'package:paroles/ui/shared/theme/app_motion.dart';

// How much of the range one notch of the wheel, or one pixel dragged, moves.
const _changePerScrollPixel = .001;
const _changePerDragPixel = .005;
const _accessibleStep = .1;

/// Turns the cover into the volume control: scroll or drag on it, and the
/// level is drawn around its edge for a moment.
class VolumeRing extends StatefulWidget {
  const VolumeRing({
    super.key,
    required this.volume,
    required this.onChanged,
    required this.child,
  });

  final double volume; // from 0 to 1
  final ValueChanged<double> onChanged; // by how much
  final Widget child;

  @override
  State<VolumeRing> createState() => _VolumeRingState();
}

class _VolumeRingState extends State<VolumeRing> {
  Timer? _hide;
  bool _isShown = false;

  void _change(double change) {
    widget.onChanged(change);
    setState(() => _isShown = true);
    _hide?.cancel();
    _hide = Timer(
      AppMotion.volumeShown,
      () => setState(() => _isShown = false),
    );
  }

  String _percentAfter(double change) =>
      '${((widget.volume + change).clamp(0.0, 1.0) * 100).round()}%';

  void _handleScroll(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    // Claimed, so the panel around the cover doesn't scroll too.
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      (_) => _change(-event.scrollDelta.dy * _changePerScrollPixel),
    );
  }

  @override
  void dispose() {
    _hide?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.slow;
    final percent = (widget.volume * 100).round();
    return Semantics(
      slider: true,
      label: 'Volume',
      value: '$percent%',
      increasedValue: _percentAfter(_accessibleStep),
      decreasedValue: _percentAfter(-_accessibleStep),
      onIncrease: () => _change(_accessibleStep),
      onDecrease: () => _change(-_accessibleStep),
      child: MouseRegion(
        cursor: SystemMouseCursors.resizeUpDown,
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerSignal: _handleScroll,
          child: GestureDetector(
            onVerticalDragUpdate: (details) =>
                _change(-details.delta.dy * _changePerDragPixel),
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                widget.child,
                Positioned.fill(
                  // Just outside the cover.
                  left: -12,
                  top: -12,
                  right: -12,
                  bottom: -12,
                  child: IgnorePointer(
                    child: AnimatedOpacity(
                      opacity: _isShown ? 1 : 0,
                      duration: duration,
                      child: AnimatedScale(
                        scale: _isShown ? 1 : .96,
                        duration: duration,
                        curve: AppMotion.settle,
                        child: CustomPaint(
                          painter: _RingPainter(widget.volume),
                        ),
                      ),
                    ),
                  ),
                ),
                IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: _isShown ? 1 : 0,
                    duration: duration,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.label,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        child: Text(
                          '$percent%',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.text,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.volume);
  final double volume;

  @override
  void paint(Canvas canvas, Size size) {
    final edge = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(24)),
      );
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(edge, line..color = AppColors.track);
    final length = edge.computeMetrics().first;
    canvas.drawPath(
      length.extractPath(0, length.length * volume),
      line..color = AppColors.solid,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.volume != volume;
}
