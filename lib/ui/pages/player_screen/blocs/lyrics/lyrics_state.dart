import 'package:equatable/equatable.dart';
import 'package:paroles/ui/pages/player_screen/blocs/lyrics/lyrics_screen_data.dart';
import 'package:paroles/ui/pages/player_screen/blocs/lyrics/lyrics_ui_state.dart';

class LyricsState extends Equatable {
  const LyricsState({
    this.screenData = const LyricsScreenData(),
    this.uiState = const LyricsUiState(),
  });

  final LyricsScreenData screenData;
  final LyricsUiState uiState;

  LyricsState copyWith({
    LyricsScreenData? screenData,
    LyricsUiState? uiState,
  }) => LyricsState(
    screenData: screenData ?? this.screenData,
    uiState: uiState ?? this.uiState,
  );

  @override
  List<Object?> get props => [screenData, uiState];
}
