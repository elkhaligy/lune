import 'package:paroles/repositories/player_repository.dart';
import 'package:paroles/repositories/responses/player_track_response.dart';

/// Stands in on systems whose player is not written yet.
class UnsupportedPlayerRepository implements PlayerRepository {
  @override
  bool get isRunning => false;
  @override
  bool get isPlaying => false;
  @override
  PlayerTrackResponse? get currentTrack => null;
  @override
  double get positionSeconds => 0;
  @override
  double get volume => 0;
  @override
  Stream<void> get changes => const Stream.empty();
  @override
  void togglePlayback() {}
  @override
  void nextTrack() {}
  @override
  void previousTrack() {}
  @override
  void playFrom(double positionSeconds) {}
  @override
  void setVolume(double volume) {}
}
