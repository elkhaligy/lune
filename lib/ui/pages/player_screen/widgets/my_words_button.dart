import 'package:flutter/material.dart';
import 'package:paroles/ui/shared/theme/app_colors.dart';

/// Opens the saved words, and says how many there are.
class MyWordsButton extends StatelessWidget {
  const MyWordsButton({
    super.key,
    required this.count,
    required this.onPressed,
  });

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'My words',
      child: TextButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.star_rounded, size: 16),
        label: Text('$count'),
        style: TextButton.styleFrom(
          foregroundColor: AppColors.text,
          backgroundColor: AppColors.glass,
        ),
      ),
    );
  }
}
