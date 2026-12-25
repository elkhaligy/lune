import 'package:equatable/equatable.dart';

class WordsFormInput extends Equatable {
  const WordsFormInput({this.word});

  final String? word; // the word being looked at

  @override
  List<Object?> get props => [word];
}
