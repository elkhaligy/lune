/// Decide which lyrics found in a library belong to a track.
library;

import 'package:paroles/services/lyrics/text_comparison.dart';
import 'package:paroles/services/thin_models/lyrics_thin_model.dart';
import 'package:paroles/services/thin_models/track_thin_model.dart';

// Recordings that differ by more than this are different versions, so timing won't fit.
const maxDurationDifferenceSeconds = 4;

const _versionWords =
    r'remaster|remastered|remasterisé|version|edit|live|mono|stereo|mix|feat\.?|'
    r'ft\.?|with|avec|bonus|acoustic|acoustique|deluxe|from';
final _versionInBrackets = RegExp(
  '\\s*[(\\[][^)\\]]*\\b(?:$_versionWords)\\b[^)\\]]*[)\\]]',
  caseSensitive: false,
);
final _versionAfterDash = RegExp(
  '\\s+-\\s+.*\\b(?:$_versionWords)\\b.*\$',
  caseSensitive: false,
);

/// Lyrics from a library that may or may not belong to the track.
class LyricsCandidate {
  const LyricsCandidate({
    required this.title,
    required this.artist,
    required this.durationSeconds,
    this.timedLyrics,
    this.untimedLyrics,
  });

  final String title;
  final String artist;
  final double durationSeconds;
  final LyricsThinModel? timedLyrics;
  final LyricsThinModel? untimedLyrics;
}

/// Turn "Song - Remastered 2011" or "Song (feat. X)" into "Song".
String removeVersionFromTitle(String title) => title
    .replaceAll(_versionInBrackets, '')
    .replaceAll(_versionAfterDash, '')
    .trim();

/// The candidate's timed lyrics if their timing fits the track, else the untimed ones.
LyricsThinModel? usableLyrics(LyricsCandidate candidate, TrackThinModel track) {
  final fits =
      track.durationSeconds == 0 ||
      _durationDifference(candidate, track) <= maxDurationDifferenceSeconds;
  if (candidate.timedLyrics != null && fits) return candidate.timedLyrics;
  return candidate.untimedLyrics;
}

/// Prefer timed lyrics, then the closest duration. Other songs are ignored.
LyricsThinModel? chooseBestLyrics(
  List<LyricsCandidate> candidates,
  TrackThinModel track,
) {
  LyricsThinModel? best;
  var bestDifference = double.infinity;
  for (final candidate in candidates) {
    final lyrics = usableLyrics(candidate, track);
    if (lyrics == null || !_isSameSong(candidate, track)) continue;
    final difference = _durationDifference(candidate, track);
    final isBetter =
        best == null ||
        (lyrics.isTimed && !best.isTimed) ||
        (lyrics.isTimed == best.isTimed && difference < bestDifference);
    if (isBetter) {
      best = lyrics;
      bestDifference = difference;
    }
  }
  return best;
}

bool _isSameSong(LyricsCandidate candidate, TrackThinModel track) {
  final candidateArtist = comparableText(candidate.artist);
  final trackArtist = comparableText(track.artist);
  if (candidateArtist.isEmpty || trackArtist.isEmpty) return false;
  final isSameArtist =
      candidateArtist.contains(trackArtist) ||
      trackArtist.contains(candidateArtist);
  return isSameArtist &&
      comparableText(removeVersionFromTitle(candidate.title)) ==
          comparableText(removeVersionFromTitle(track.title));
}

double _durationDifference(LyricsCandidate candidate, TrackThinModel track) =>
    (candidate.durationSeconds - track.durationSeconds).abs();
