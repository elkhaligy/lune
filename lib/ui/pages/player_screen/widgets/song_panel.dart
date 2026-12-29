import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lune/core/text_script.dart';
import 'package:lune/ui/pages/player_screen/blocs/lyrics/lyrics_bloc.dart';
import 'package:lune/ui/pages/player_screen/blocs/lyrics/lyrics_event.dart';
import 'package:lune/ui/pages/player_screen/blocs/playback/playback_bloc.dart';
import 'package:lune/ui/pages/player_screen/blocs/playback/playback_event.dart';
import 'package:lune/ui/pages/player_screen/blocs/playback/playback_state.dart';
import 'package:lune/ui/pages/player_screen/widgets/cover_art.dart';
import 'package:lune/ui/pages/player_screen/widgets/line_controls.dart';
import 'package:lune/ui/pages/player_screen/widgets/seek_bar.dart';
import 'package:lune/ui/pages/player_screen/widgets/song_controls.dart';
import 'package:lune/ui/pages/player_screen/widgets/volume_ring.dart';
import 'package:lune/ui/pages/player_screen/widgets/word_sync_badge.dart';
import 'package:lune/ui/shared/theme/app_colors.dart';
import 'package:lune/ui/shared/theme/app_typography.dart';

/// The cover, the song's name and everything that can be pressed.
class SongPanel extends StatelessWidget {
  const SongPanel({super.key, required this.coverSize});
  final double coverSize;

  @override
  Widget build(BuildContext context) {
    final (track, cover) = context.select(
      (PlaybackBloc bloc) =>
          (bloc.state.screenData.track, bloc.state.screenData.cover),
    );
    final isPlaying = context.select(
      (PlaybackBloc bloc) => bloc.state.uiState.isPlaying,
    );
    final (isLooping, showsTranslation) = context.select(
      (LyricsBloc bloc) => (
        bloc.state.formInput.isLooping,
        bloc.state.formInput.showsTranslation,
      ),
    );
    final (isWordTimed, language) = context.select(
      (LyricsBloc bloc) => (
        bloc.state.screenData.isWordTimed,
        bloc.state.screenData.lyrics?.language ?? '',
      ),
    );
    final playbackBloc = context.read<PlaybackBloc>();
    final lyricsBloc = context.read<LyricsBloc>();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: coverSize.clamp(120, 640)),
          // Only this rebuilds as the volume moves.
          child: BlocSelector<PlaybackBloc, PlaybackState, double>(
            selector: (state) => state.uiState.volume,
            builder: (context, volume) => VolumeRing(
              volume: volume,
              onChanged: (change) =>
                  playbackBloc.add(PlaybackVolumeChanged(change)),
              child: CoverArt(cover: cover, isPlaying: isPlaying),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          track?.title ?? 'Lune',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textDirection: isRightToLeftText(track?.title ?? '')
              ? TextDirection.rtl
              : TextDirection.ltr,
          style: display(26, text: track?.title),
        ),
        const SizedBox(height: 4),
        Text(
          track?.artist ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textDirection: isRightToLeftText(track?.artist ?? '')
              ? TextDirection.rtl
              : TextDirection.ltr,
          style: const TextStyle(fontSize: 14, color: AppColors.textQuiet),
        ),
        const SizedBox(height: 8),
        WordSyncBadge(isShown: isWordTimed, language: language),
        const SizedBox(height: 6),
        BlocSelector<PlaybackBloc, PlaybackState, double>(
          selector: (state) => state.uiState.positionSeconds,
          builder: (context, positionSeconds) => SeekBar(
            positionSeconds: positionSeconds,
            durationSeconds: track?.durationSeconds ?? 0,
            onSelected: (seconds) =>
                playbackBloc.add(PlaybackPositionSelected(seconds)),
          ),
        ),
        const SizedBox(height: 10),
        SongControls(
          isPlaying: isPlaying,
          onPlay: () => playbackBloc.add(const PlaybackToggled()),
          onPrevious: () =>
              playbackBloc.add(const PlaybackTrackSkipped(isForward: false)),
          onNext: () =>
              playbackBloc.add(const PlaybackTrackSkipped(isForward: true)),
        ),
        const SizedBox(height: 18),
        LineControls(
          isLooping: isLooping,
          showsTranslation: showsTranslation,
          onPrevious: () => lyricsBloc.add(const LyricsLineStepped(-1)),
          onNext: () => lyricsBloc.add(const LyricsLineStepped(1)),
          onLoop: () => lyricsBloc.add(const LyricsLoopToggled()),
          onTranslation: () => lyricsBloc.add(const LyricsTranslationToggled()),
        ),
      ],
    );
  }
}
