import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lune/ui/pages/player_screen/blocs/words/words_bloc.dart';
import 'package:lune/ui/pages/player_screen/blocs/words/words_event.dart';
import 'package:lune/ui/pages/player_screen/blocs/words/words_state.dart';
import 'package:lune/ui/pages/player_screen/widgets/word_card.dart';
import 'package:lune/ui/shared/theme/app_motion.dart';

// Room a card needs below a word before it goes above instead.
const _cardRoom = 220.0;
const _gap = 20.0;

/// Lays the card of the picked word over the lyrics, beside where it was
/// clicked. It fades in and out, and glides from one word to the next.
class WordLookupLayer extends StatelessWidget {
  const WordLookupLayer({super.key, required this.anchor});

  /// Where the word was clicked, from the layer's top left.
  final Offset anchor;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WordsBloc, WordsState>(
      builder: (context, state) => AnimatedSwitcher(
        duration: _duration(context),
        child: state.formInput.word == null
            ? const SizedBox.expand()
            : _card(context, state, state.formInput.word!),
      ),
    );
  }

  Duration _duration(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppMotion.slow;

  Widget _card(BuildContext context, WordsState state, String word) {
    final bloc = context.read<WordsBloc>();
    final saved = state.screenData.savedWords;
    final card = WordCard(
      word: word,
      meaning: state.screenData.meaning,
      hasFailed: state.uiState.error != null,
      isSaved: saved.any((each) => each.word == word),
      savedCount: saved.length,
      onSaveToggled: () => bloc.add(const WordsSaveToggled()),
      onRetry: () => bloc.add(
        WordsWordTapped(
          word,
          pausesSong: false,
          line: state.formInput.line,
          language: state.formInput.language,
        ),
      ),
      onClose: () => bloc.add(const WordsLookupClosed()),
    );
    return LayoutBuilder(
      key: const ValueKey('card'),
      builder: (context, box) => TweenAnimationBuilder<Offset>(
        tween: Tween(end: anchor),
        duration: _duration(context),
        curve: AppMotion.settle,
        builder: (context, anchor, child) => TweenAnimationBuilder<double>(
          tween: Tween(end: this.anchor.dy + _cardRoom > box.maxHeight ? 1 : 0),
          duration: _duration(context),
          curve: AppMotion.settle,
          builder: (context, above, child) => CustomSingleChildLayout(
            delegate: _BesideWord(anchor, above),
            child: child,
          ),
          child: child,
        ),
        child: card,
      ),
    );
  }
}

/// Below the word, or above it, without running off the sides.
class _BesideWord extends SingleChildLayoutDelegate {
  const _BesideWord(this.anchor, this.above);
  final Offset anchor;
  final double above; // 0 below the word, 1 above it

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
    clampDouble(
      anchor.dx - childSize.width / 2,
      0,
      max(0, size.width - childSize.width),
    ),
    lerpDouble(anchor.dy + _gap, anchor.dy - _gap - childSize.height, above)!,
  );

  @override
  bool shouldRelayout(_BesideWord old) =>
      old.anchor != anchor || old.above != above;
}
