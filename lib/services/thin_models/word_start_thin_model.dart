import 'package:equatable/equatable.dart';

/// When one word of a line starts, in songs that say so.
class WordStartThinModel extends Equatable {
  const WordStartThinModel(this.letter, this.seconds, [this.endSeconds]);

  final int letter; // where the word begins in the line's text
  final double seconds;
  final double? endSeconds; // null when the next word follows at once

  @override
  List<Object?> get props => [letter, seconds, endSeconds];
}
