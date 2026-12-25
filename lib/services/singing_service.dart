import 'package:paroles/services/singing/word_timing.dart';
import 'package:paroles/services/thin_models/lyrics_thin_model.dart';
import 'package:paroles/services/thin_models/singing_thin_model.dart';

// A song counts as timed word by word when most of its sung lines are.
const _wordTimedShare = .7;
// Just past a line's end is the line finishing. Further is the reader seeking.
const _loopSlackSeconds = 1.0;

/// Where the singer is in the lyrics.
class SingingService {
  const SingingService();

  /// How fast this song is sung. Worked out once per song.
  double buildSecondsPerSyllable(LyricsThinModel lyrics) =>
      secondsPerSyllable(lyrics);

  /// Whether the fill follows real word times rather than an estimate.
  bool isWordTimed(LyricsThinModel lyrics) {
    final sung = lyrics.lines.where((line) => line.text.isNotEmpty);
    if (!lyrics.isTimed || sung.isEmpty) return false;
    final timed = sung.where((line) => line.wordStarts.isNotEmpty);
    return timed.length >= sung.length * _wordTimedShare;
  }

  SingingThinModel buildSinging(
    LyricsThinModel lyrics, {
    required double positionSeconds,
    required double songDurationSeconds,
    required double secondsPerSyllable,
    int? loopedLineIndex,
  }) {
    if (!lyrics.isTimed) return const SingingThinModel();
    final lines = lyrics.lines;
    double endOf(int index) => index + 1 < lines.length
        ? lines[index + 1].startSeconds!
        : songDurationSeconds;

    if (loopedLineIndex != null) {
      final end = endOf(loopedLineIndex);
      if (positionSeconds >= end && positionSeconds < end + _loopSlackSeconds) {
        return SingingThinModel(
          lineIndex: loopedLineIndex,
          sungShare: 1,
          repeatFromSeconds: lines[loopedLineIndex].startSeconds,
        );
      }
    }
    final index = lines.lastIndexWhere(
      (line) => line.startSeconds! <= positionSeconds,
    );
    if (index < 0) return const SingingThinModel();
    return SingingThinModel(
      lineIndex: index,
      sungShare: sungShare(
        lines[index],
        positionSeconds: positionSeconds,
        lineEndSeconds: endOf(index),
        secondsPerSyllable: secondsPerSyllable,
      ),
    );
  }
}
