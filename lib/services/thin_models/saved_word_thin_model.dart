import 'package:equatable/equatable.dart';

class SavedWordThinModel extends Equatable {
  const SavedWordThinModel(this.word, this.meaning);

  final String word;
  final String meaning;

  @override
  List<Object?> get props => [word, meaning];
}
