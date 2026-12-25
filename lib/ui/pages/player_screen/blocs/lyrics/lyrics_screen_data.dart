import 'package:equatable/equatable.dart';
import 'package:paroles/services/thin_models/lyrics_thin_model.dart';

class LyricsScreenData extends Equatable {
  const LyricsScreenData({this.lyrics, this.secondsPerSyllable = 0});

  final LyricsThinModel? lyrics;
  final double secondsPerSyllable;

  @override
  List<Object?> get props => [lyrics, secondsPerSyllable];
}
