import 'package:equatable/equatable.dart';
import 'package:paroles/ui/pages/player_screen/blocs/words/words_form_input.dart';
import 'package:paroles/ui/pages/player_screen/blocs/words/words_screen_data.dart';
import 'package:paroles/ui/pages/player_screen/blocs/words/words_ui_state.dart';

class WordsState extends Equatable {
  const WordsState({
    this.screenData = const WordsScreenData(),
    this.formInput = const WordsFormInput(),
    this.uiState = const WordsUiState(),
  });

  final WordsScreenData screenData;
  final WordsFormInput formInput;
  final WordsUiState uiState;

  WordsState copyWith({
    WordsScreenData? screenData,
    WordsFormInput? formInput,
    WordsUiState? uiState,
  }) => WordsState(
    screenData: screenData ?? this.screenData,
    formInput: formInput ?? this.formInput,
    uiState: uiState ?? this.uiState,
  );

  @override
  List<Object?> get props => [screenData, formInput, uiState];
}
