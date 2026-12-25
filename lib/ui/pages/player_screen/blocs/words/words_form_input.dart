import 'package:equatable/equatable.dart';

class WordsFormInput extends Equatable {
  const WordsFormInput({this.word, this.line = '', this.song = ''});

  final String? word; // the word being looked at
  final String line; // where it was picked
  final String song;

  @override
  List<Object?> get props => [word, line, song];
}
