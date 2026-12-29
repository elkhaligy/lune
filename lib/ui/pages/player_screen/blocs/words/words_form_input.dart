import 'package:equatable/equatable.dart';

class WordsFormInput extends Equatable {
  const WordsFormInput({
    this.word,
    this.line = '',
    this.song = '',
    this.language = '',
  });

  final String? word; // the word being looked at
  final String line; // where it was picked
  final String song;
  final String language; // detected song language, for retries

  @override
  List<Object?> get props => [word, line, song, language];
}
