import 'package:flutter/material.dart';
import 'package:paroles/core/app_failure.dart';
import 'package:paroles/ui/pages/player_screen/blocs/lyrics/lyrics_load_status.dart';
import 'package:paroles/ui/shared/theme/app_colors.dart';
import 'package:paroles/ui/shared/theme/app_typography.dart';

/// Says plainly why there are no lyrics.
class LyricsMessage extends StatelessWidget {
  const LyricsMessage({
    super.key,
    required this.status,
    required this.failure,
    required this.onRetry,
  });

  final LyricsLoadStatus status;
  final AppFailure? failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final (title, description) = _words();
    final canRetry =
        status == LyricsLoadStatus.failure && failure is! NotFoundFailure;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          Text(title, textAlign: TextAlign.center, style: display(26)),
          if (description.isNotEmpty)
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSoft),
            ),
          if (canRetry)
            FilledButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }

  (String, String) _words() => switch (status) {
    LyricsLoadStatus.playerClosed => (
      'Spotify is closed',
      'Open Spotify and play a song.',
    ),
    LyricsLoadStatus.nothingPlaying => (
      'Nothing playing',
      'Play a song in Spotify to see its lyrics.',
    ),
    LyricsLoadStatus.advertisement => (
      'Ad break',
      'Lyrics return with the next song.',
    ),
    LyricsLoadStatus.loading ||
    LyricsLoadStatus.success => ('Finding lyrics…', ''),
    LyricsLoadStatus.failure => switch (failure) {
      NotFoundFailure() => (
        'No lyrics for this song',
        "The LRCLIB library doesn't have it yet.",
      ),
      NetworkFailure() => (
        "Couldn't reach the lyrics service",
        'Check your internet connection.',
      ),
      _ => ("Couldn't get the lyrics", 'Try again a little later.'),
    },
  };
}
