import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lune/ui/pages/player_screen/blocs/lyrics/lyrics_bloc.dart';
import 'package:lune/ui/pages/player_screen/blocs/lyrics/lyrics_event.dart';
import 'package:lune/ui/pages/player_screen/blocs/lyrics/lyrics_state.dart';
import 'package:lune/ui/pages/player_screen/blocs/words/words_bloc.dart';
import 'package:lune/ui/pages/player_screen/blocs/words/words_event.dart';
import 'package:lune/ui/pages/player_screen/blocs/words/words_state.dart';
import 'package:lune/ui/pages/player_screen/widgets/lyrics_message.dart';
import 'package:lune/ui/pages/player_screen/widgets/lyrics_notice.dart';
import 'package:lune/ui/pages/player_screen/widgets/lyrics_view.dart';
import 'package:lune/ui/pages/player_screen/widgets/word_lookup_layer.dart';

/// The lyrics, or why there are none.
class LyricsPanel extends StatefulWidget {
  const LyricsPanel({super.key});

  @override
  State<LyricsPanel> createState() => _LyricsPanelState();
}

class _LyricsPanelState extends State<LyricsPanel> {
  // Changes every frame, so only the line being sung listens to it.
  late final _sungShare = ValueNotifier<double>(
    context.read<LyricsBloc>().state.uiState.sungShare,
  );

  // Where the last word was clicked, to put its card beside it.
  Offset _wordAnchor = Offset.zero;

  void _pickWord(String token, Offset position, bool pausesSong, String line) {
    final box = context.findRenderObject()! as RenderBox;
    final language =
        context.read<LyricsBloc>().state.screenData.lyrics?.language ?? '';
    setState(() => _wordAnchor = box.globalToLocal(position));
    context.read<WordsBloc>().add(
      WordsWordTapped(
        token,
        pausesSong: pausesSong,
        line: line,
        language: language,
      ),
    );
  }

  @override
  void dispose() {
    _sungShare.dispose();
    super.dispose();
  }

  bool _isOtherThanSungShare(LyricsState previous, LyricsState current) =>
      previous.screenData != current.screenData ||
      previous.formInput != current.formInput ||
      previous.uiState.copyWith(sungShare: 0) !=
          current.uiState.copyWith(sungShare: 0);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: BlocConsumer<LyricsBloc, LyricsState>(
            listener: (context, state) =>
                _sungShare.value = state.uiState.sungShare,
            buildWhen: _isOtherThanSungShare,
            builder: _buildState,
          ),
        ),
        Positioned.fill(child: WordLookupLayer(anchor: _wordAnchor)),
      ],
    );
  }

  Widget _buildState(BuildContext context, LyricsState state) {
    final bloc = context.read<LyricsBloc>();
    void retry() => bloc.add(const LyricsRetryRequested());
    final lyrics = state.screenData.lyrics;
    if (lyrics == null) {
      return LyricsMessage(
        status: state.uiState.loadStatus,
        failure: state.uiState.loadError,
        onRetry: retry,
      );
    }
    return Column(
      children: [
        LyricsNotice(
          hasTranslationFailed: state.uiState.translationError != null,
          isTimed: lyrics.isTimed,
          onRetry: retry,
        ),
        Expanded(
          // Saving a word redraws its underline.
          child: BlocSelector<WordsBloc, WordsState, Set<String>>(
            selector: (state) => {
              for (final each in state.screenData.savedWords) each.word,
            },
            builder: (context, savedWords) => LyricsView(
              // A new song starts at its top.
              key: ValueKey(
                Object.hashAll(lyrics.lines.map((line) => line.text)),
              ),
              lyrics: lyrics,
              savedWords: savedWords,
              onWordTapped: _pickWord,
              currentLineIndex: state.uiState.currentLineIndex,
              lineProgress: _sungShare,
              showsTranslation: state.formInput.showsTranslation,
              onLineSelected: (index) {
                context.read<WordsBloc>().add(const WordsLineSelected());
                bloc.add(LyricsLineSelected(index));
              },
            ),
          ),
        ),
      ],
    );
  }
}
