import 'package:paroles/ui/shared/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// A short line above the lyrics when something about them is missing.
class LyricsNotice extends StatelessWidget {
  const LyricsNotice({
    super.key,
    required this.hasTranslationFailed,
    required this.isTimed,
    required this.onRetry,
  });

  final bool hasTranslationFailed;
  final bool isTimed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final notice = hasTranslationFailed
        ? "Couldn't translate this song"
        : isTimed
        ? null
        : "No timing for this song, so it won't follow the music";
    if (notice == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16, right: 28),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Text(
              notice,
              style: const TextStyle(color: AppColors.textSoft),
            ),
          ),
          if (hasTranslationFailed)
            TextButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}
