import 'package:equatable/equatable.dart';

import '../../domain/lyrics.dart';

enum LyricsStatus {
  playerClosed,
  nothingPlaying,
  advertisement,
  searching,
  notFound,
  libraryUnavailable,
  ready,
}

class LyricsState extends Equatable {
  const LyricsState(
    this.status, {
    this.lyrics,
    this.currentLineIndex,
    this.hasTranslationFailed = false,
    this.isLooping = false,
    this.showsTranslation = true,
  });

  final LyricsStatus status;
  final Lyrics? lyrics; // set only when ready
  final int? currentLineIndex;
  final bool hasTranslationFailed;
  final bool isLooping;
  final bool showsTranslation;

  @override
  List<Object?> get props => [
    status,
    lyrics,
    currentLineIndex,
    hasTranslationFailed,
    isLooping,
    showsTranslation,
  ];
}
