import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paroles/ui/pages/player_screen/blocs/lyrics/lyrics_bloc.dart';
import 'package:paroles/ui/pages/player_screen/blocs/lyrics/lyrics_event.dart';
import 'package:paroles/ui/pages/player_screen/blocs/lyrics/lyrics_state.dart';
import 'package:paroles/ui/pages/player_screen/widgets/lyrics_message.dart';
import 'package:paroles/ui/pages/player_screen/widgets/lyrics_notice.dart';
import 'package:paroles/ui/pages/player_screen/widgets/lyrics_view.dart';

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
    return BlocConsumer<LyricsBloc, LyricsState>(
      listener: (context, state) => _sungShare.value = state.uiState.sungShare,
      buildWhen: _isOtherThanSungShare,
      builder: _buildState,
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
          child: LyricsView(
            // A new song starts at its top.
            key: ValueKey(
              Object.hashAll(lyrics.lines.map((line) => line.text)),
            ),
            lyrics: lyrics,
            currentLineIndex: state.uiState.currentLineIndex,
            lineProgress: _sungShare,
            showsTranslation: state.formInput.showsTranslation,
            onLineSelected: (index) => bloc.add(LyricsLineSelected(index)),
          ),
        ),
      ],
    );
  }
}
