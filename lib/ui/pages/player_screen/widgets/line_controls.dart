import 'package:paroles/ui/shared/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// The line being sung: go back, repeat it, go on, and show its English.
class LineControls extends StatelessWidget {
  const LineControls({
    super.key,
    required this.isLooping,
    required this.showsTranslation,
    required this.onPrevious,
    required this.onNext,
    required this.onLoop,
    required this.onTranslation,
  });

  final bool isLooping;
  final bool showsTranslation;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onLoop;
  final VoidCallback onTranslation;

  @override
  Widget build(BuildContext context) {
    Widget button(
      IconData icon,
      String name,
      VoidCallback onPressed, {
      bool isOn = false,
    }) => IconButton(
      onPressed: onPressed,
      tooltip: name,
      isSelected: isOn,
      icon: Icon(icon, size: 20),
      style: IconButton.styleFrom(
        foregroundColor: isOn ? AppColors.text : AppColors.textSoft,
        backgroundColor: isOn ? AppColors.selected : Colors.transparent,
      ),
    );
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.glass,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 6, 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 2,
            children: [
              const Text(
                'Line',
                style: TextStyle(fontSize: 12, color: AppColors.textQuiet),
              ),
              const SizedBox(width: 4),
              button(Icons.chevron_left_rounded, 'Previous line', onPrevious),
              button(
                Icons.repeat_one_rounded,
                'Repeat this line',
                onLoop,
                isOn: isLooping,
              ),
              button(Icons.chevron_right_rounded, 'Next line', onNext),
              button(
                Icons.translate_rounded,
                'Show English',
                onTranslation,
                isOn: showsTranslation,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
