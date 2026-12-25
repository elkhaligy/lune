import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:paroles/core/app_failure.dart';

class WordsUiState extends Equatable {
  const WordsUiState({this.error, this.shouldResume = false});

  final AppFailure? error;
  final bool shouldResume; // the song was paused to look at a word

  WordsUiState copyWith({
    ValueGetter<AppFailure?>? error,
    bool? shouldResume,
  }) => WordsUiState(
    error: error == null ? this.error : error(),
    shouldResume: shouldResume ?? this.shouldResume,
  );

  @override
  List<Object?> get props => [error, shouldResume];
}
