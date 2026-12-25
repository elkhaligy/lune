import 'package:equatable/equatable.dart';

/// When one word of a line starts, in songs that say so.
class WordStart extends Equatable {
  const WordStart(this.letter, this.seconds, [this.endSeconds]);
  final int letter; // where the word begins in the line's text
  final double seconds;
  final double? endSeconds; // null when the next word follows at once

  @override
  List<Object?> get props => [letter, seconds, endSeconds];
}

class LyricLine extends Equatable {
  const LyricLine(
    this.text, {
    this.startSeconds,
    this.translation = '',
    this.wordStarts = const [],
    this.endSeconds,
  });

  final String text; // empty for an instrumental gap
  final double? startSeconds; // null when the song has no timing
  final String translation; // empty when the line needs none

  final List<WordStart> wordStarts; // empty when only the line is timed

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

class Lyrics extends Equatable {
  const Lyrics(this.lines, {this.isTranslated = false});

  final List<LyricLine> lines;
  final bool isTranslated;

  bool get isTimed => lines.isNotEmpty && lines.first.startSeconds != null;

  Lyrics withTranslations(List<String> translations) {
    assert(translations.length == lines.length);
    return Lyrics([
      for (var index = 0; index < lines.length; index++)
        LyricLine(
          lines[index].text,
          startSeconds: lines[index].startSeconds,
          translation: translations[index],
          wordStarts: lines[index].wordStarts,
          endSeconds: lines[index].endSeconds,
        ),
    ], isTranslated: true);
  }

  /// The line being sung, or null before the first line or without timing.
  int? lineIndexAt(double positionSeconds) {
    if (!isTimed) return null;
    final index = lines.lastIndexWhere(
      (line) => line.startSeconds! <= positionSeconds,
    );
    return index < 0 ? null : index;
  }

  /// When the given line stops being sung, or null without timing.
  double? lineEndSeconds(int index, double songDurationSeconds) {
    if (!isTimed) return null;
    if (index + 1 < lines.length) return lines[index + 1].startSeconds;
    return songDurationSeconds;
  }

  @override
  List<Object?> get props => [lines, isTranslated];
}
