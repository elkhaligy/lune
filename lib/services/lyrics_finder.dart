import '../domain/lyrics.dart';
import '../domain/song_matching.dart';
import '../domain/track.dart';
import 'ports.dart';

/// Track in, its best lyrics out.
class LyricsFinder {
  const LyricsFinder(this._library);
  final LyricsLibrary _library;

  /// Returns null if the library has none. May throw [ServiceUnavailable].
  Future<Lyrics?> find(Track track) async {
    final exactCandidate = await _library.findExact(track);
    final exact = exactCandidate == null
        ? null
        : usableLyrics(exactCandidate, track);
    if (exact != null && exact.isTimed) return exact;

    final candidates = await _library.search(
      removeVersionFromTitle(track.title),
      track.artist,
    );
    final searched = chooseBestLyrics(candidates, track);
    if (searched != null && searched.isTimed) return searched;
    return exact ?? searched;
  }
}
