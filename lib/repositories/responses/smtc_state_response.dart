/// What the Windows runner says Spotify is doing.
class SmtcStateResponse {
  const SmtcStateResponse({
    required this.title,
    required this.artist,
    required this.album,
    required this.isPlaying,
    required this.durationSeconds,
    required this.positionSeconds,
    required this.positionAgeSeconds,
    required this.reportStamp,
    required this.coverVersion,
    this.volume,
  });

  factory SmtcStateResponse.fromMap(Map<String, Object?> map) =>
      SmtcStateResponse(
        title: map['title']! as String,
        artist: map['artist']! as String,
        album: map['album']! as String,
        isPlaying: map['isPlaying']! as bool,
        durationSeconds: map['durationSeconds']! as double,
        positionSeconds: map['positionSeconds']! as double,
        positionAgeSeconds: map['positionAgeSeconds']! as double,
        reportStamp: map['reportStamp']! as int,
        coverVersion: map['coverVersion']! as int,
        volume: map['volume'] as double?,
      );

  final String title;
  final String artist;
  final String album;
  final bool isPlaying;
  final double durationSeconds;

  /// Where the song was when Spotify last reported, [positionAgeSeconds] ago.
  final double positionSeconds;
  final double positionAgeSeconds;

  /// Differs for each of Spotify's reports.
  final int reportStamp;

  /// Goes up when the cover picture changes. 0 while there is none.
  final int coverVersion;
  final double? volume; // from 0 to 1
}
