import 'package:paroles/repositories/responses/player_track_response.dart';

/// The music player on this computer. Each system has its own.
abstract interface class PlayerRepository {
  bool get isRunning;
  bool get isPlaying;
  PlayerTrackResponse? get currentTrack;
  double get positionSeconds;

  /// Fires when the track, play state or position jumps.
  Stream<void> get changes;

  void togglePlayback();
  void nextTrack();
  void previousTrack();
  void playFrom(double positionSeconds);
}
