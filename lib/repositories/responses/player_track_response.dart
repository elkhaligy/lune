/// The song as the player describes it.
class PlayerTrackResponse {
  const PlayerTrackResponse({
    required this.id,
    this.title = '',
    this.artist = '',
    this.album = '',
    this.durationSeconds = 0,
    this.coverUrl = '',
    this.isAdvertisement = false,
  });

  final String id;
  final String title;
  final String artist;
  final String album;
  final double durationSeconds;
  final String coverUrl;
  final bool isAdvertisement;
}
