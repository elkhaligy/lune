import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:paroles/core/app_failure.dart';
import 'package:paroles/ui/pages/player_screen/blocs/lyrics/lyrics_load_status.dart';

class LyricsUiState extends Equatable {
  const LyricsUiState({
    this.loadStatus = LyricsLoadStatus.playerClosed,
    this.loadError,
    this.translationError,
    this.currentLineIndex,
    this.sungShare = 0,
    this.isLooping = false,
    this.showsTranslation = true,
  });

  final LyricsLoadStatus loadStatus;
  final AppFailure? loadError;
  final AppFailure? translationError;
  final int? currentLineIndex;
  final double sungShare;
  final bool isLooping;
  final bool showsTranslation;

  LyricsUiState copyWith({
    LyricsLoadStatus? loadStatus,
    ValueGetter<AppFailure?>? loadError,
    ValueGetter<AppFailure?>? translationError,
    ValueGetter<int?>? currentLineIndex,
    double? sungShare,
    bool? isLooping,
    bool? showsTranslation,
  }) => LyricsUiState(
    loadStatus: loadStatus ?? this.loadStatus,
    loadError: loadError == null ? this.loadError : loadError(),
    translationError: translationError == null
        ? this.translationError
        : translationError(),
    currentLineIndex: currentLineIndex == null
        ? this.currentLineIndex
        : currentLineIndex(),
    sungShare: sungShare ?? this.sungShare,
    isLooping: isLooping ?? this.isLooping,
    showsTranslation: showsTranslation ?? this.showsTranslation,
  );

  @override
  List<Object?> get props => [
    loadStatus,
    loadError,
    translationError,
    currentLineIndex,
    sungShare,
    isLooping,
    showsTranslation,
  ];
}
