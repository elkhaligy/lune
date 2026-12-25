import 'package:equatable/equatable.dart';
import 'package:paroles/services/thin_models/track_thin_model.dart';

class PlaybackThinModel extends Equatable {
  const PlaybackThinModel({
    this.track,
    this.isPlaying = false,
    this.positionSeconds = 0,
    this.volume = 0,
  });

  final TrackThinModel? track;
  final bool isPlaying;
  final double positionSeconds;
  final double volume; // from 0 to 1

  @override
  List<Object?> get props => [track, isPlaying, positionSeconds, volume];
}
