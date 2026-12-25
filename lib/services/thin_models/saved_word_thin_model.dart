import 'package:equatable/equatable.dart';

class SavedWordThinModel extends Equatable {
  const SavedWordThinModel(
    this.word,
    this.meaning, {
    this.line = '',
    this.song = '',
  });

  final String word;
  final String meaning;
  final String line; // where it was heard, empty when unknown
  final String song;

  @override
  List<Object?> get props => [word, meaning, line, song];
}
