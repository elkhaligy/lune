import 'package:flutter/material.dart';

import 'package:paroles/ui/shared/theme/app_colors.dart';
import 'package:paroles/ui/shared/theme/app_motion.dart';

/// One thin line that thickens and shows a knob under the pointer.
class SeekBar extends StatefulWidget {
  const SeekBar({
    super.key,
    required this.positionSeconds,
    required this.durationSeconds,
    required this.onSelected,
  });

  final double positionSeconds;
  final double durationSeconds;
  final ValueChanged<double> onSelected;

  @override
  State<SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<SeekBar> {
  bool _isHovered = false;
  double? _draggedFraction;

  @override
  Widget build(BuildContext context) {
    final duration = widget.durationSeconds;
    final fraction =
        _draggedFraction ??
        (duration > 0
            ? (widget.positionSeconds / duration).clamp(0.0, 1.0)
            : 0.0);
    final isActive = _isHovered || _draggedFraction != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LayoutBuilder(
          builder: (context, box) {
            void drag(Offset position) => setState(
              () => _draggedFraction = (position.dx / box.maxWidth).clamp(
                0.0,
                .999,
              ),
            );
            void release() {
              final selected = _draggedFraction;
              if (selected != null) widget.onSelected(selected * duration);
              setState(() => _draggedFraction = null);
            }

            return Semantics(
              slider: true,
              label: 'Song position',
              value: _time(fraction * duration),
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                onEnter: (_) => setState(() => _isHovered = true),
                onExit: (_) => setState(() => _isHovered = false),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (details) => drag(details.localPosition),
                  onTapUp: (_) => release(),
                  onHorizontalDragStart: (details) =>
                      drag(details.localPosition),
                  onHorizontalDragUpdate: (details) =>
                      drag(details.localPosition),
                  onHorizontalDragEnd: (_) => release(),
                  child: SizedBox(
                    height: 24,
                    child: Stack(
                      alignment: Alignment.centerLeft,
                      clipBehavior: Clip.none,
                      children: [
                        AnimatedContainer(
                          duration: AppMotion.fast,
                          height: isActive ? 6 : 4,
                          width: box.maxWidth,
                          decoration: BoxDecoration(
                            color: AppColors.track,
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                        AnimatedContainer(
                          duration: AppMotion.fast,
                          height: isActive ? 6 : 4,
                          // Width follows the song at once; only height animates.
                          child: OverflowBox(
                            alignment: Alignment.centerLeft,
                            minWidth: box.maxWidth * fraction,
                            maxWidth: box.maxWidth * fraction,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: AppColors.solid,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ),
                        Positioned(
                          left: box.maxWidth * fraction - 6,
                          child: AnimatedScale(
                            scale: isActive ? 1 : 0,
                            duration: AppMotion.fast,
                            child: const DecoratedBox(
                              decoration: BoxDecoration(
                                color: AppColors.solid,
                                shape: BoxShape.circle,
                              ),
                              child: SizedBox.square(dimension: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        DefaultTextStyle.merge(
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textQuiet,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text(_time(fraction * duration)), Text(_time(duration))],
          ),
        ),
      ],
    );
  }
}

String _time(double seconds) {
  final whole = seconds.floor();
  return '${whole ~/ 60}:${(whole % 60).toString().padLeft(2, '0')}';
}
