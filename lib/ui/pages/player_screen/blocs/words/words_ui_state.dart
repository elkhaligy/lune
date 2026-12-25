import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:paroles/core/app_failure.dart';

class WordsUiState extends Equatable {
  const WordsUiState({
    this.error,
    this.shouldResume = false,
    this.exportedPath,
    this.exportError,
  });

  final AppFailure? error;
  final bool shouldResume; // the song was paused to look at a word
  final String? exportedPath;
  final AppFailure? exportError;

  WordsUiState copyWith({
    ValueGetter<AppFailure?>? error,
    bool? shouldResume,
    ValueGetter<String?>? exportedPath,
    ValueGetter<AppFailure?>? exportError,
  }) => WordsUiState(
    error: error == null ? this.error : error(),
    shouldResume: shouldResume ?? this.shouldResume,
    exportedPath: exportedPath == null ? this.exportedPath : exportedPath(),
    exportError: exportError == null ? this.exportError : exportError(),
  );

  @override
  List<Object?> get props => [error, shouldResume, exportedPath, exportError];
}
