import 'package:http/http.dart' as http;

import '../domain/lyrics.dart';
import '../domain/song_matching.dart';
import '../domain/track.dart';
import '../services/ports.dart';
import 'lrc_parser.dart';
import 'lyricsfile_parser.dart';
import 'web_request.dart';

const _notFoundCodes = {400, 404};

/// LyricsLibrary backed by LRCLIB, a free online library.
class LrclibLibrary implements LyricsLibrary {
  const LrclibLibrary(this._client);
  final http.Client _client;

  @override
  Future<LyricsCandidate?> findExact(Track track) async {
    final record = await requestJson(
      _client,
      Uri.https('lrclib.net', '/api/get', {
        'track_name': track.title,
        'artist_name': track.artist,
        'album_name': track.album,
        'duration': '${track.durationSeconds.round()}',
      }),
      notFoundCodes: _notFoundCodes,
    );
    return record is Map<String, dynamic> ? candidateFromRecord(record) : null;
  }

  @override
  Future<List<LyricsCandidate>> search(String title, String artist) async {
    final records = await requestJson(
      _client,
      Uri.https('lrclib.net', '/api/search', {
        'track_name': title,
        'artist_name': artist,
      }),
      notFoundCodes: _notFoundCodes,
    );
    if (records is! List) return const [];
    return [
      for (final record in records.whereType<Map<String, dynamic>>())
        candidateFromRecord(record),
    ];
  }
}

LyricsCandidate candidateFromRecord(Map<String, dynamic> record) {
  String text(String key) => record[key] is String ? record[key] as String : '';
  final timed = addWordTimes(
    parseLrc(text('syncedLyrics')),
    text('lyricsfile'),
  );
  var plain = text('plainLyrics');
  if (plain.isEmpty) plain = timed.map((line) => line.text).join('\n');
  plain = plain.trim();
  final duration = record['duration'];
  return LyricsCandidate(
    title: text('trackName'),
    artist: text('artistName'),
    durationSeconds: duration is num ? duration.toDouble() : 0,
    timedLyrics: timed.isEmpty ? null : Lyrics(timed),
    untimedLyrics: plain.isEmpty
        ? null
        : Lyrics([
            for (final line in plain.split('\n')) LyricLine(line.trim()),
          ]),
  );
}
