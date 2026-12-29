import 'dart:typed_data';

import 'package:lune/repositories/responses/player_track_response.dart';

/// Starts a cover URL whose picture the player holds itself.
const playerCoverPrefix = 'player:';

/// The music player on this computer. Each system has its own.
abstract interface class PlayerRepository {
  bool get isRunning;
  bool get isPlaying;
  PlayerTrackResponse? get currentTrack;
  double get positionSeconds;
  double get volume; // from 0 to 1

  /// Fires when the track, play state or position jumps.
  Stream<void> get changes;

  /// The picture behind a [playerCoverPrefix] URL, or null if it is gone.
  Future<Uint8List?> readCover(String coverUrl);

  void togglePlayback();
  void nextTrack();
  void previousTrack();
  void playFrom(double positionSeconds);
  void setVolume(double volume);
}
