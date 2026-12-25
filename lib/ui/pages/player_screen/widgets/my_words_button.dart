import 'package:flutter/material.dart';
import 'package:paroles/ui/shared/theme/app_colors.dart';

/// Opens the saved words, and says how many there are.
class MyWordsButton extends StatelessWidget {
  const MyWordsButton({
    super.key,
    required this.count,
    required this.onPressed,
    this.isOpen = false,
  });

  /// Filled like the popup that pours out of it.
  final bool isOpen;

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'My words',
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.text,
          backgroundColor: isOpen ? AppColors.card : AppColors.glass,
          // As tall as the capsule of window buttons beside it.
          fixedSize: const Size.fromHeight(36),
          minimumSize: const Size(64, 36),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            const Icon(Icons.star_rounded, size: 17),
            Text('$count', style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
