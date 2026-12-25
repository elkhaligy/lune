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
  Stream<SongThinModel> get songChanges =>
      changes.map((_) => buildSong()).distinct();

  SongThinModel buildSong() => SongThinModel(
    isPlayerRunning: _playerRepository.isRunning,
    track: _buildTrack(_playerRepository.currentTrack),
  );

  PlaybackThinModel buildPlayback() => PlaybackThinModel(
    track: _buildTrack(_playerRepository.currentTrack),
    isPlaying: _playerRepository.isPlaying,
    positionSeconds: _playerRepository.positionSeconds,
  );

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
