import 'package:equatable/equatable.dart';
import 'package:paroles/ui/pages/player_screen/blocs/lyrics/lyrics_form_input.dart';
import 'package:paroles/ui/pages/player_screen/blocs/lyrics/lyrics_screen_data.dart';
import 'package:paroles/ui/pages/player_screen/blocs/lyrics/lyrics_ui_state.dart';

class LyricsState extends Equatable {
  const LyricsState({
    this.screenData = const LyricsScreenData(),
    this.formInput = const LyricsFormInput(),
    this.uiState = const LyricsUiState(),
  });

  final LyricsScreenData screenData;
  final LyricsFormInput formInput;
  final LyricsUiState uiState;

  LyricsState copyWith({
    LyricsScreenData? screenData,
    LyricsFormInput? formInput,
    LyricsUiState? uiState,
  }) => LyricsState(
    screenData: screenData ?? this.screenData,
    formInput: formInput ?? this.formInput,
    uiState: uiState ?? this.uiState,
  );

  @override
  List<Object?> get props => [screenData, formInput, uiState];
}
