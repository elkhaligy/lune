import '../domain/track.dart';
import '../services/ports.dart';

/// Stands in on systems whose player is not written yet.
class UnsupportedPlayer implements MusicPlayer {
  @override
  bool get isRunning => false;
  @override
  bool get isPlaying => false;
  @override
  Track? get currentTrack => null;
  @override
  double get positionSeconds => 0;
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
  Future<void> dispose() async {}
}
