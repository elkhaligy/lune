import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paroles/app/service_locator.dart';
import 'package:paroles/ui/pages/player_screen/blocs/lyrics/lyrics_bloc.dart';
import 'package:paroles/ui/pages/player_screen/blocs/lyrics/lyrics_event.dart';
import 'package:paroles/ui/pages/player_screen/blocs/playback/playback_bloc.dart';
import 'package:paroles/ui/pages/player_screen/blocs/playback/playback_event.dart';
import 'package:paroles/ui/pages/player_screen/blocs/playback/playback_state.dart';
import 'package:paroles/ui/pages/player_screen/widgets/player_background.dart';
import 'package:paroles/ui/pages/player_screen/widgets/player_layout.dart';

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key, this.windowBar});
  final Widget Function(String? songId)? windowBar;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<PlaybackBloc>()),
        BlocProvider(create: (_) => getIt<LyricsBloc>()),
      ],
      child: _PlayerScreenBody(windowBar: windowBar),
    );
  }
}

class _PlayerScreenBody extends StatefulWidget {
  const _PlayerScreenBody({this.windowBar});
  final Widget Function(String? songId)? windowBar;

  @override
  State<_PlayerScreenBody> createState() => _PlayerScreenBodyState();
}

class _PlayerScreenBodyState extends State<_PlayerScreenBody>
    with SingleTickerProviderStateMixin {
  // Asks for the position on every frame, so the words fill smoothly.
  late final Ticker _ticker = createTicker((_) => _tick());

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _tick() {
    context.read<PlaybackBloc>().add(const PlaybackPositionTicked());
    context.read<LyricsBloc>().add(const LyricsPositionTicked());
  }

  void _followPlayback(BuildContext context, PlaybackState state) {
    final isPlaying = state.uiState.isPlaying;
    if (isPlaying && !_ticker.isActive) _ticker.start();
    if (!isPlaying && _ticker.isActive) _ticker.stop();
    if (!isPlaying) _tick();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<PlaybackBloc, PlaybackState>(
        listener: _followPlayback,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const PlayerBackground(),
            Column(
              children: [
                if (widget.windowBar case final windowBar?)
                  BlocSelector<PlaybackBloc, PlaybackState, String?>(
                    selector: (state) => state.screenData.track?.id,
                    builder: (context, songId) => windowBar(songId),
                  ),
                const Expanded(child: PlayerLayout()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
