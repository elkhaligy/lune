import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:paroles/services/thin_models/saved_word_thin_model.dart';

class WordsScreenData extends Equatable {
  const WordsScreenData({this.savedWords = const [], this.meaning});

  final List<SavedWordThinModel> savedWords;
  final String? meaning; // of the picked word

  WordsScreenData copyWith({
    List<SavedWordThinModel>? savedWords,
    ValueGetter<String?>? meaning,
  }) => WordsScreenData(
    savedWords: savedWords ?? this.savedWords,
    meaning: meaning == null ? this.meaning : meaning(),
  );

  @override
  List<Object?> get props => [savedWords, meaning];
}
