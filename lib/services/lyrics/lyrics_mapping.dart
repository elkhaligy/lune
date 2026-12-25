import 'package:paroles/repositories/responses/lrclib_record_response.dart';
import 'package:paroles/services/lyrics/lrc_parser.dart';
import 'package:paroles/services/lyrics/lyrics_matching.dart';
import 'package:paroles/services/lyrics/lyricsfile_parser.dart';
import 'package:paroles/services/thin_models/lyric_line_thin_model.dart';
import 'package:paroles/services/thin_models/lyrics_thin_model.dart';

/// A library record as lyrics that may or may not belong to the track.
LyricsCandidate candidateFromResponse(LrclibRecordResponse response) {
  final timed = addWordTimes(
    parseLrc(response.syncedLyrics),
    response.lyricsfile,
  );
  var plain = response.plainLyrics;
  if (plain.isEmpty) plain = timed.map((line) => line.text).join('\n');
  plain = plain.trim();
  return LyricsCandidate(
    title: response.trackName,
    artist: response.artistName,
    durationSeconds: response.durationSeconds,
    timedLyrics: timed.isEmpty ? null : LyricsThinModel(timed, isTimed: true),
    untimedLyrics: plain.isEmpty
        ? null
        : LyricsThinModel([
            for (final line in plain.split('\n'))
              LyricLineThinModel(line.trim()),
          ]),
  );
}
