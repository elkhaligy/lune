import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paroles/ui/pages/player_screen/blocs/words/words_bloc.dart';
import 'package:paroles/ui/pages/player_screen/blocs/words/words_event.dart';
import 'package:paroles/ui/pages/player_screen/blocs/words/words_state.dart';
import 'package:paroles/ui/pages/player_screen/widgets/word_card.dart';

// Room a card needs below a word before it goes above instead.
const _cardRoom = 200.0;
const _gap = 20.0;

/// Lays the card of the picked word over the lyrics, beside where it was
/// clicked.
class WordLookupLayer extends StatelessWidget {
  const WordLookupLayer({super.key, required this.anchor});

  /// Where the word was clicked, from the layer's top left.
  final Offset anchor;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<WordsBloc>();
    return BlocBuilder<WordsBloc, WordsState>(
      builder: (context, state) {
        final word = state.formInput.word;
        if (word == null) return const SizedBox.shrink();
        final saved = state.screenData.savedWords;
        return LayoutBuilder(
          builder: (context, box) {
            final isAbove = anchor.dy + _cardRoom > box.maxHeight;
            final double left = clampDouble(
              anchor.dx - WordCard.width / 2,
              0.0,
              max(0.0, box.maxWidth - WordCard.width),
            );
            return Stack(
              children: [
                // A click anywhere else puts the word away.
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => bloc.add(const WordsLookupClosed()),
                  ),
                ),
                Positioned(
                  left: left,
                  top: isAbove ? null : anchor.dy + _gap,
                  bottom: isAbove ? box.maxHeight - anchor.dy + _gap : null,
                  child: WordCard(
                    key: ValueKey(word),
                    word: word,
                    meaning: state.screenData.meaning,
                    hasFailed: state.uiState.error != null,
                    isSaved: saved.any((each) => each.word == word),
                    savedCount: saved.length,
                    onSaveToggled: () => bloc.add(const WordsSaveToggled()),
                    onRetry: () =>
                        bloc.add(WordsWordTapped(word, pausesSong: false)),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
