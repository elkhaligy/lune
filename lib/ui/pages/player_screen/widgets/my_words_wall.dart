import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paroles/ui/pages/player_screen/blocs/words/words_bloc.dart';
import 'package:paroles/ui/pages/player_screen/blocs/words/words_event.dart';
import 'package:paroles/ui/pages/player_screen/blocs/words/words_state.dart';
import 'package:paroles/ui/pages/player_screen/widgets/bubble_shape.dart';
import 'package:paroles/ui/pages/player_screen/widgets/word_tile.dart';
import 'package:paroles/ui/shared/theme/app_colors.dart';
import 'package:paroles/ui/shared/theme/app_typography.dart';

const _popupWidth = 620.0;
const _popupHeight = 500.0;
const _popupTop = 12.0;
const _margin = 16.0;
// How far along the popup its neck sits, when there is room.
const _neckShare = .8;
// Cards are at least this wide, and fill the row.
const _tileWidth = 180.0;
const _gap = 12.0;

/// Every saved word as a card, newest first, in a popup over the player.
class MyWordsWall extends StatelessWidget {
  const MyWordsWall({super.key, required this.anchor, required this.onClosed});

  /// Where the neck ends: the bottom of the button that opens this, from the
  /// top right of the space the popup is laid in.
  final Offset anchor;
  final VoidCallback onClosed;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<WordsBloc>();
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): onClosed},
      child: Focus(
        autofocus: true,
        // A click beside the popup closes it.
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onClosed,
          child: LayoutBuilder(
            builder: (context, box) => _popup(box.biggest, bloc),
          ),
        ),
      ),
    );
  }

  Widget _popup(Size space, WordsBloc bloc) {
    final width = min(_popupWidth, space.width - _margin * 2);
    final neckX = space.width - anchor.dx;
    // Under the button, leaning left, and inside the window.
    final left = clampDouble(
      neckX - width * _neckShare,
      _margin,
      space.width - width - _margin,
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: left,
          top: _popupTop,
          width: width,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: min(_popupHeight, space.height - _popupTop - _margin),
            ),
            child: GestureDetector(
              onTap: () {}, // inside the popup is not beside it
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: AppColors.card,
                  shape: BubbleShape(
                    neckX: neckX - left,
                    neckHeight: _popupTop - anchor.dy,
                  ),
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    child: BlocBuilder<WordsBloc, WordsState>(
                      builder: (context, state) => _content(state, bloc),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _content(WordsState state, WordsBloc bloc) {
    final words = state.screenData.savedWords.reversed.toList();
    final exportedPath = state.uiState.exportedPath;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _gap,
      children: [
        Row(
          children: [
            Expanded(child: Text('My words', style: display(25))),
            IconButton(
              onPressed: onClosed,
              tooltip: 'Back to the song',
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
        Text(
          words.length == 1
              ? '1 word from your songs'
              : '${words.length} words from your songs',
          style: const TextStyle(color: AppColors.textQuiet),
        ),
        Flexible(
          child: words.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Text(
                    'No words yet.\nClick a word in a song to keep it.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSoft),
                  ),
                )
              : LayoutBuilder(
                  builder: (context, box) => _wall(box, state, bloc),
                ),
        ),
        if (state.uiState.exportError != null)
          const Text(
            "Couldn't write the file",
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSoft),
          )
        else if (exportedPath != null)
          Text(
            'Saved to $exportedPath',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSoft),
          ),
        if (words.isNotEmpty)
          Center(
            child: FilledButton(
              onPressed: () => bloc.add(const WordsExportRequested()),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.solid,
                foregroundColor: AppColors.ink,
                minimumSize: const Size(260, 52),
              ),
              child: const Text('Export as a file'),
            ),
          ),
      ],
    );
  }

  Widget _wall(BoxConstraints box, WordsState state, WordsBloc bloc) {
    final columns = (box.maxWidth ~/ (_tileWidth + _gap)).clamp(1, 6);
    final width = (box.maxWidth - _gap * (columns - 1)) / columns;
    return SingleChildScrollView(
      child: Wrap(
        spacing: _gap,
        runSpacing: _gap,
        children: [
          for (final word in state.screenData.savedWords.reversed)
            SizedBox(
              key: ValueKey(word.word),
              width: width,
              child: WordTile(
                word: word,
                onRemoved: () => bloc.add(WordsWordForgotten(word.word)),
              ),
            ),
        ],
      ),
    );
  }
}
