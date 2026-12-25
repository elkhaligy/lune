import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paroles/app/service_locator.dart';
import 'package:paroles/ui/pages/player_screen/blocs/lyrics/lyrics_bloc.dart';
import 'package:paroles/ui/pages/player_screen/blocs/lyrics/lyrics_event.dart';
import 'package:paroles/ui/pages/player_screen/blocs/playback/playback_bloc.dart';
import 'package:paroles/ui/pages/player_screen/blocs/playback/playback_event.dart';
import 'package:paroles/ui/pages/player_screen/blocs/playback/playback_state.dart';
import 'package:paroles/ui/pages/player_screen/blocs/words/words_bloc.dart';
import 'package:paroles/ui/pages/player_screen/blocs/words/words_event.dart';
import 'package:paroles/ui/pages/player_screen/blocs/words/words_state.dart';
import 'package:paroles/ui/pages/player_screen/widgets/behind_wall.dart';
import 'package:paroles/ui/pages/player_screen/widgets/my_words_button.dart';
import 'package:paroles/ui/pages/player_screen/widgets/my_words_wall.dart';
import 'package:paroles/ui/pages/player_screen/widgets/player_background.dart';
import 'package:paroles/ui/pages/player_screen/widgets/player_layout.dart';
import 'package:paroles/ui/shared/theme/app_motion.dart';

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key, this.windowBar});
  final Widget Function(String? songId, Widget actions)? windowBar;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<PlaybackBloc>()),
        BlocProvider(create: (_) => getIt<LyricsBloc>()),
        BlocProvider(create: (_) => getIt<WordsBloc>()),
      ],
      child: _PlayerScreenBody(windowBar: windowBar),
    );
  }
}

class _PlayerScreenBody extends StatefulWidget {
  const _PlayerScreenBody({this.windowBar});
  final Widget Function(String? songId, Widget actions)? windowBar;

  @override
  State<_PlayerScreenBody> createState() => _PlayerScreenBodyState();
}

class _PlayerScreenBodyState extends State<_PlayerScreenBody>
    with SingleTickerProviderStateMixin {
  // Every frame, so the glow slides and a new line is on time.
  late final Ticker _glowTicker = createTicker(
    (_) => context.read<LyricsBloc>().add(const LyricsGlowTicked()),
  );
  // Far less often, for everything else that follows the song.
  Timer? _positionTimer;
  bool _isWallOpen = false;
  // Where the popup pours from: the star button, seen from the top right of
  // the space below the title bar, so it holds when the window is resized.
  Offset _wallOrigin = Offset.zero;
  final _buttonKey = GlobalKey();
  final _spaceKey = GlobalKey();

  @override
  void dispose() {
    _glowTicker.dispose();
    _positionTimer?.cancel();
    super.dispose();
  }

  void _updatePosition() {
    context.read<PlaybackBloc>().add(const PlaybackPositionTicked());
    context.read<LyricsBloc>().add(const LyricsPositionTicked());
  }

  void _followPlayback(BuildContext context, PlaybackState state) {
    if (!state.uiState.isPlaying) {
      _glowTicker.stop();
      _positionTimer?.cancel();
      _positionTimer = null;
      _updatePosition();
      return;
    }
    if (!_glowTicker.isActive) _glowTicker.start();
    _positionTimer ??= Timer.periodic(
      AppMotion.positionInterval,
      (_) => _updatePosition(),
    );
  }

  void _toggleWall() {
    // A card left open would hang over the wall.
    context.read<WordsBloc>().add(const WordsLookupClosed());
    final button = _buttonKey.currentContext?.findRenderObject();
    final space = _spaceKey.currentContext?.findRenderObject();
    setState(() {
      if (button is RenderBox && space is RenderBox) {
        final bottom = space.globalToLocal(
          button.localToGlobal(button.size.bottomCenter(Offset.zero)),
        );
        // A little inside the button, so the two join.
        _wallOrigin = Offset(space.size.width - bottom.dx, bottom.dy - 4);
      }
      _isWallOpen = !_isWallOpen;
    });
  }

  Widget _myWordsButton() => BlocSelector<WordsBloc, WordsState, int>(
    selector: (state) => state.screenData.savedWords.length,
    builder: (context, count) => MyWordsButton(
      key: _buttonKey,
      count: count,
      isOpen: _isWallOpen,
      onPressed: _toggleWall,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<PlaybackBloc, PlaybackState>(
        // Its own updates would otherwise ask for the next one without end.
        listenWhen: (previous, current) =>
            previous.screenData != current.screenData ||
            previous.uiState.isPlaying != current.uiState.isPlaying ||
            !current.uiState.isPlaying,
        listener: _followPlayback,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const PlayerBackground(),
            // A click on nothing in particular puts a word's card away. Words,
            // lines and buttons answer their own clicks first.
            Builder(
              builder: (context) => GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () =>
                    context.read<WordsBloc>().add(const WordsLookupClosed()),
              ),
            ),
            Column(
              children: [
                if (widget.windowBar case final windowBar?)
                  BlocSelector<PlaybackBloc, PlaybackState, String?>(
                    selector: (state) => state.screenData.track?.id,
                    builder: (context, songId) =>
                        windowBar(songId, _myWordsButton()),
                  ),
                Expanded(
                  key: _spaceKey,
                  child: BehindWall(
                    isOpen: _isWallOpen,
                    origin: _wallOrigin,
                    wall: MyWordsWall(
                      anchor: _wallOrigin,
                      onClosed: _toggleWall,
                    ),
                    child: const PlayerLayout(),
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
