import 'package:paroles/repositories/player_repository.dart';
import 'package:paroles/repositories/responses/player_track_response.dart';
import 'package:paroles/services/thin_models/playback_thin_model.dart';
import 'package:paroles/services/thin_models/song_thin_model.dart';
import 'package:paroles/services/thin_models/track_thin_model.dart';

/// What the player is doing, and what a person can ask it to do.
class PlaybackService {
  const PlaybackService(this._playerRepository);
  final PlayerRepository _playerRepository;

  /// Fires when the track, play state or position jumps.
  Stream<void> get changes => _playerRepository.changes;

  /// Fires only when another song comes on, or the player opens or closes.
  Stream<SongThinModel> get songChanges {
    // Compared with the song on now, so a late listener isn't told of one
    // that was already playing.
    var last = buildSong();
    return changes.map((_) => buildSong()).where((song) {
      final isNew = song != last;
      last = song;
      return isNew;
    });
  }

  SongThinModel buildSong() => SongThinModel(
    isPlayerRunning: _playerRepository.isRunning,
    track: _buildTrack(_playerRepository.currentTrack),
  );

  PlaybackThinModel buildPlayback() => PlaybackThinModel(
    track: _buildTrack(_playerRepository.currentTrack),
    isPlaying: _playerRepository.isPlaying,
    positionSeconds: _playerRepository.positionSeconds,
    volume: _playerRepository.volume,
  );

  /// Louder for a positive change, quieter for a negative one.
  void changeVolume(double change) => _playerRepository.setVolume(
    (_playerRepository.volume + change).clamp(0.0, 1.0),
  );

  /// Pauses, and says whether there was something to pause.
  bool pause() {
    final wasPlaying = _playerRepository.isPlaying;
    if (wasPlaying) _playerRepository.togglePlayback();
    return wasPlaying;
  }

  void resume() {
    if (!_playerRepository.isPlaying) _playerRepository.togglePlayback();
  }

  void togglePlayback() => _playerRepository.togglePlayback();
  void skipToNext() => _playerRepository.nextTrack();
  void skipToPrevious() => _playerRepository.previousTrack();
  void playFrom(double positionSeconds) =>
      _playerRepository.playFrom(positionSeconds);

  TrackThinModel? _buildTrack(PlayerTrackResponse? response) => response == null
      ? null
      : TrackThinModel(
          id: response.id,
          title: response.title,
          artist: response.artist,
          album: response.album,
          durationSeconds: response.durationSeconds,
          isAdvertisement: response.isAdvertisement,
          coverUrl: response.coverUrl,
        );
}
