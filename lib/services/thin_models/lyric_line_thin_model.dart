import 'package:equatable/equatable.dart';
import 'package:paroles/services/thin_models/word_start_thin_model.dart';

class LyricLineThinModel extends Equatable {
  const LyricLineThinModel(
    this.text, {
    this.startSeconds,
    this.translation = '',
    this.wordStarts = const [],
    this.endSeconds,
  });

  final String text; // empty for an instrumental gap
  final double? startSeconds; // null when the song has no timing
  final String translation; // empty when the line needs none
  final List<WordStartThinModel> wordStarts; // empty when only lines are timed

  /// When the singing stops, which may be long before the next line.
  final double? endSeconds;

  @override
  List<Object?> get props => [
    text,
    startSeconds,
    translation,
    wordStarts,
    endSeconds,
  ];
}
