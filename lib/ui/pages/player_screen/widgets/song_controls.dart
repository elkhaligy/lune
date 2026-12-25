import 'package:flutter/material.dart';

import 'package:paroles/ui/shared/theme/app_colors.dart';

/// The whole song: previous, play or pause, next.
class SongControls extends StatelessWidget {
  const SongControls({
    super.key,
    required this.isPlaying,
    required this.onPlay,
    required this.onPrevious,
    required this.onNext,
  });

  final bool isPlaying;
  final VoidCallback onPlay;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    Widget skip(IconData icon, String name, VoidCallback onPressed) =>
        IconButton(
          onPressed: onPressed,
          tooltip: name,
          icon: Icon(icon, size: 34, color: AppColors.text),
        );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 20,
      children: [
        skip(Icons.skip_previous_rounded, 'Previous song', onPrevious),
        IconButton(
          onPressed: onPlay,
          tooltip: isPlaying ? 'Pause' : 'Play',
          style: IconButton.styleFrom(
            backgroundColor: AppColors.solid,
            foregroundColor: AppColors.ink,
            fixedSize: const Size.square(64),
          ),
          icon: Icon(
            isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
            size: 32,
          ),
        ),
        skip(Icons.skip_next_rounded, 'Next song', onNext),
      ],
    );
  }
}
