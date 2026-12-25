import 'package:equatable/equatable.dart';
import 'package:paroles/services/thin_models/track_thin_model.dart';

/// What the player has on.
class SongThinModel extends Equatable {
  const SongThinModel({this.isPlayerRunning = false, this.track});

  final bool isPlayerRunning;
  final TrackThinModel? track;

  @override
  List<Object?> get props => [isPlayerRunning, track?.id];
}
