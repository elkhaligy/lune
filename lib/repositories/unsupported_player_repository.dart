import 'dart:typed_data';

import 'package:lune/repositories/player_repository.dart';
import 'package:lune/repositories/responses/player_track_response.dart';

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
  Future<Uint8List?> readCover(String coverUrl) async => null;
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
