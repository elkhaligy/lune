import 'package:equatable/equatable.dart';
import 'package:paroles/ui/pages/player_screen/blocs/playback/playback_screen_data.dart';
import 'package:paroles/ui/pages/player_screen/blocs/playback/playback_ui_state.dart';

class PlaybackState extends Equatable {
  const PlaybackState({
    this.screenData = const PlaybackScreenData(),
    this.uiState = const PlaybackUiState(),
  });

  final PlaybackScreenData screenData;
  final PlaybackUiState uiState;

  PlaybackState copyWith({
    PlaybackScreenData? screenData,
    PlaybackUiState? uiState,
  }) => PlaybackState(
    screenData: screenData ?? this.screenData,
    uiState: uiState ?? this.uiState,
  );

  @override
  List<Object?> get props => [screenData, uiState];
}
