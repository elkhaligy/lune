import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/lyrics/lyrics_bloc.dart';
import '../blocs/lyrics/lyrics_event.dart';
import '../blocs/lyrics/lyrics_state.dart';
import '../blocs/playback/playback_bloc.dart';
import '../blocs/playback/playback_event.dart';
import '../blocs/playback/playback_state.dart';
import '../domain/lyrics.dart';
import '../domain/word_timing.dart';
import 'components/cover_art.dart';
import 'components/cover_background.dart';
import 'components/lyrics_view.dart';
import 'components/seek_bar.dart';
import 'components/line_controls.dart';
import 'components/song_controls.dart';
import 'theme.dart';

const _narrowWidth = 600.0;
const _largeWidth = 1200.0;

/// Title and description for each status without lyrics.
const _messages = {
  LyricsStatus.playerClosed: (
    'Spotify is closed',
    'Open Spotify and play a song.',
  ),
  LyricsStatus.nothingPlaying: (
    'Nothing playing',
    'Play a song in Spotify to see its lyrics.',
  ),
  LyricsStatus.advertisement: ('Ad break', 'Lyrics return with the next song.'),
  LyricsStatus.searching: ('Finding lyrics…', ''),
  LyricsStatus.notFound: (
    'No lyrics for this song',
    "The LRCLIB library doesn't have it yet.",
  ),
  LyricsStatus.libraryUnavailable: (
    "Couldn't reach the lyrics service",
    'Check your internet connection.',
  ),
};

class PlayerPage extends StatefulWidget {
  const PlayerPage({super.key, this.windowBar});

  /// The title bar, on systems with a window of their own.
  final Widget? windowBar;

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage>
    with SingleTickerProviderStateMixin {
  // Asks for the position on every frame, so the line and the words fill smoothly.
  late final Ticker _ticker = createTicker((_) {
    context.read<PlaybackBloc>().add(const PositionTicked());
    context.read<LyricsBloc>().add(const PositionMoved());
  });

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _tickWhilePlaying(bool isPlaying) {
    if (isPlaying && !_ticker.isActive) _ticker.start();
    if (!isPlaying && _ticker.isActive) _ticker.stop();
  }

  @override
  Widget build(BuildContext context) {
    _tickWhilePlaying(context.read<PlaybackBloc>().state.isPlaying);
    return Scaffold(
      body: BlocListener<PlaybackBloc, PlaybackState>(
        listener: (context, state) {
          _tickWhilePlaying(state.isPlaying);
          if (!state.isPlaying) {
            context.read<LyricsBloc>().add(const PositionMoved());
          }
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            BlocSelector<PlaybackBloc, PlaybackState, Object?>(
              selector: (state) => state.cover,
              builder: (context, _) => CoverBackground(
                cover: context.read<PlaybackBloc>().state.cover,
              ),
            ),
            Column(
              children: [
                ?widget.windowBar,
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      if (box.maxWidth < _narrowWidth) {
                        return const Padding(
                          padding: EdgeInsets.fromLTRB(24, 16, 24, 0),
                          child: Column(
                            children: [
                              _SongPanel(coverSize: 160),
                              Expanded(child: _LyricsPanel()),
                            ],
                          ),
                        );
                      }
                      if (box.maxWidth >= _largeWidth) {
                        return _Stage(box.biggest);
                      }
                      return Padding(
                        padding: const EdgeInsets.only(left: 36),
                        child: Row(
                          spacing: 36,
                          children: [
                            SizedBox(
                              width: (box.maxWidth * .38).clamp(240, 440),
                              child: Center(
                                child: SingleChildScrollView(
                                  // The cover throws its shadow past the panel.
                                  clipBehavior: Clip.none,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 24,
                                  ),
                                  // Leaves room for the title and buttons in a low window.
                                  child: _SongPanel(
                                    coverSize: box.maxHeight - 320,
                                  ),
                                ),
                              ),
                            ),
                            const Expanded(child: _LyricsPanel()),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Large screens: cover and lyrics centred as one group, with type to match.
class _Stage extends StatelessWidget {
  const _Stage(this.size);
  final Size size;

  @override
  Widget build(BuildContext context) {
    final scale = min(size.width / 1100, size.height / 560).clamp(1.0, 1.8);
    return MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: size.width * .06,
        children: [
          SizedBox(
            width: (size.width * .325).clamp(360, 640),
            child: Center(
              child: SingleChildScrollView(
                // The cover throws its shadow past the panel.
                clipBehavior: Clip.none,
                child: _SongPanel(coverSize: size.height - 340 - 40 * scale),
              ),
            ),
          ),
          SizedBox(width: size.width * .48, child: const _LyricsPanel()),
        ],
      ),
    );
  }
}

class _SongPanel extends StatelessWidget {
  const _SongPanel({required this.coverSize});
  final double coverSize;

  @override
  Widget build(BuildContext context) {
    final (track, cover, isPlaying) = context.select(
      (PlaybackBloc bloc) =>
          (bloc.state.track, bloc.state.cover, bloc.state.isPlaying),
    );
    final lyrics = context.watch<LyricsBloc>().state;
    final lyricsBloc = context.read<LyricsBloc>();
    final playbackBloc = context.read<PlaybackBloc>();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: coverSize.clamp(120, 640)),
          child: CoverArt(cover: cover, isPlaying: isPlaying),
        ),
        const SizedBox(height: 24),
        Text(
          track?.title ?? 'Paroles',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: display(26),
        ),
        const SizedBox(height: 4),
        Text(
          track?.artist ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14, color: Colors.white60),
        ),
        const SizedBox(height: 14),
        BlocSelector<PlaybackBloc, PlaybackState, double>(
          selector: (state) => state.positionSeconds,
          builder: (context, position) => SeekBar(
            positionSeconds: position,
            durationSeconds: track?.durationSeconds ?? 0,
            onSelected: (seconds) =>
                playbackBloc.add(PositionSelected(seconds)),
          ),
        ),
        const SizedBox(height: 10),
        SongControls(
          isPlaying: isPlaying,
          onPlay: () => playbackBloc.add(const PlaybackToggled()),
          onPrevious: () =>
              playbackBloc.add(const TrackSkipped(isForward: false)),
          onNext: () => playbackBloc.add(const TrackSkipped(isForward: true)),
        ),
        const SizedBox(height: 18),
        LineControls(
          isLooping: lyrics.isLooping,
          showsTranslation: lyrics.showsTranslation,
          onPrevious: () => lyricsBloc.add(const LineStepped(-1)),
          onNext: () => lyricsBloc.add(const LineStepped(1)),
          onLoop: () => lyricsBloc.add(const LoopToggled()),
          onTranslation: () => lyricsBloc.add(const TranslationToggled()),
        ),
      ],
    );
  }
}

class _LyricsPanel extends StatefulWidget {
  const _LyricsPanel();

  @override
  State<_LyricsPanel> createState() => _LyricsPanelState();
}

class _LyricsPanelState extends State<_LyricsPanel> {
  // Changes every frame, so only the line being sung listens to it.
  final _lineProgress = ValueNotifier<double>(0);
  List<LyricLine>? _ratedLines;
  double _secondsPerSyllable = 0;

  @override
  void initState() {
    super.initState();
    _measure();
  }

  @override
  void dispose() {
    _lineProgress.dispose();
    super.dispose();
  }

  void _measure() {
    final state = context.read<LyricsBloc>().state;
    final playback = context.read<PlaybackBloc>().state;
    final lyrics = state.lyrics;
    final current = state.currentLineIndex;
    if (lyrics == null || current == null) return;
    if (!identical(lyrics.lines, _ratedLines)) {
      _ratedLines = lyrics.lines;
      _secondsPerSyllable = secondsPerSyllable(lyrics);
    }
    _lineProgress.value = sungShare(
      lyrics.lines[current],
      positionSeconds: playback.positionSeconds,
      lineEndSeconds: lyrics.lineEndSeconds(
        current,
        playback.track?.durationSeconds ?? 0,
      )!,
      secondsPerSyllable: _secondsPerSyllable,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PlaybackBloc, PlaybackState>(
      listener: (context, _) => _measure(),
      child: BlocConsumer<LyricsBloc, LyricsState>(
        listener: (context, _) => _measure(),
        builder: _buildState,
      ),
    );
  }

  Widget _buildState(BuildContext context, LyricsState state) {
    final lyrics = state.lyrics;
    final bloc = context.read<LyricsBloc>();
    if (lyrics == null) {
      final (title, description) = _messages[state.status]!;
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
                style: const TextStyle(color: Colors.white70),
              ),
            if (state.status == LyricsStatus.libraryUnavailable)
              FilledButton(
                onPressed: () => bloc.add(const RetryRequested()),
                child: const Text('Try again'),
              ),
          ],
        ),
      );
    }
    final current = state.currentLineIndex;
    final notice = state.hasTranslationFailed
        ? "Couldn't translate this song"
        : lyrics.isTimed
        ? null
        : "No timing for this song, so it won't follow the music";
    return Column(
      children: [
        if (notice != null)
          Padding(
            padding: const EdgeInsets.only(top: 16, right: 28),
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Text(
                    notice,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
                if (state.hasTranslationFailed)
                  TextButton(
                    onPressed: () => bloc.add(const RetryRequested()),
                    child: const Text('Try again'),
                  ),
              ],
            ),
          ),
        Expanded(
          child: LyricsView(
            // A new song starts at its top.
            key: ValueKey(
              lyrics.lines.isEmpty
                  ? null
                  : Object.hashAll(lyrics.lines.map((line) => line.text)),
            ),
            lyrics: lyrics,
            currentLineIndex: current,
            lineProgress: _lineProgress,
            showsTranslation: state.showsTranslation,
            onLineSelected: (index) => bloc.add(LineSelected(index)),
          ),
        ),
      ],
    );
  }
}
