import 'package:flutter/material.dart';

import 'package:lune/ui/pages/player_screen/widgets/eclipse_button.dart';
import 'package:lune/ui/shared/theme/app_colors.dart';
import 'package:lune/ui/shared/theme/app_motion.dart';

/// The whole song: previous, play or pause, next.
class SongControls extends StatefulWidget {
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
  State<SongControls> createState() => _SongControlsState();
}

class _SongControlsState extends State<SongControls>
    with SingleTickerProviderStateMixin {
  late final _sweep = AnimationController(
    vsync: this,
    duration: AppMotion.sweep,
  );
  int _direction = 1; // 1 toward the next song, -1 toward the previous

  void _skip(int direction, VoidCallback skipSong) {
    skipSong();
    if (MediaQuery.disableAnimationsOf(context)) return;
    setState(() => _direction = direction);
    _sweep.forward(from: 0);
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget skip(IconData icon, String name, VoidCallback onPressed) =>
        IconButton(
          onPressed: onPressed,
          // No tooltip: the symbol is known. The name is for screen readers.
          icon: Icon(
            icon,
            size: 34,
            color: AppColors.text,
            semanticLabel: name,
          ),
        );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 20,
      children: [
        skip(
          Icons.skip_previous_rounded,
          'Previous song',
          () => _skip(-1, widget.onPrevious),
        ),
        EclipseButton(
          isPlaying: widget.isPlaying,
          onPressed: widget.onPlay,
          sweep: _sweep,
          sweepDirection: _direction,
        ),
        skip(
          Icons.skip_next_rounded,
          'Next song',
          () => _skip(1, widget.onNext),
        ),
      ],
    );
  }
}
