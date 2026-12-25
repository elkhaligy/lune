import 'package:equatable/equatable.dart';

/// What the reader has picked. It outlasts the song it was picked on.
class LyricsFormInput extends Equatable {
  const LyricsFormInput({this.isLooping = false, this.showsTranslation = true});

  final bool isLooping;
  final bool showsTranslation;

  LyricsFormInput copyWith({bool? isLooping, bool? showsTranslation}) =>
      LyricsFormInput(
        isLooping: isLooping ?? this.isLooping,
        showsTranslation: showsTranslation ?? this.showsTranslation,
      );

  @override
  List<Object?> get props => [isLooping, showsTranslation];
}
