import 'package:equatable/equatable.dart';
import 'package:lune/services/thin_models/lyrics_thin_model.dart';

class LyricsScreenData extends Equatable {
  const LyricsScreenData({
    this.lyrics,
    this.secondsPerSyllable = 0,
    this.isWordTimed = false,
  });

  final LyricsThinModel? lyrics;
  final double secondsPerSyllable;
  final bool isWordTimed;

  @override
  List<Object?> get props => [lyrics, secondsPerSyllable, isWordTimed];
}
