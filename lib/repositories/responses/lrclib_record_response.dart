/// One song as LRCLIB sends it.
class LrclibRecordResponse {
  const LrclibRecordResponse({
    this.trackName = '',
    this.artistName = '',
    this.durationSeconds = 0,
    this.syncedLyrics = '',
    this.plainLyrics = '',
    this.lyricsfile = '',
  });

  factory LrclibRecordResponse.fromJson(Map<String, dynamic> json) {
    String text(String key) => json[key] is String ? json[key] as String : '';
    final duration = json['duration'];
    return LrclibRecordResponse(
      trackName: text('trackName'),
      artistName: text('artistName'),
      durationSeconds: duration is num ? duration.toDouble() : 0,
      syncedLyrics: text('syncedLyrics'),
      plainLyrics: text('plainLyrics'),
      lyricsfile: text('lyricsfile'),
    );
  }

  final String trackName;
  final String artistName;
  final double durationSeconds;
  final String syncedLyrics;
  final String plainLyrics;
  final String lyricsfile;
}
