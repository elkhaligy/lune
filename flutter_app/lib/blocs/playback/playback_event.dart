import 'dart:typed_data';

sealed class PlaybackEvent {
  const PlaybackEvent();
}

class PlayerChanged extends PlaybackEvent {
  const PlayerChanged();
}

class PositionTicked extends PlaybackEvent {
  const PositionTicked();
}

class PlaybackToggled extends PlaybackEvent {
  const PlaybackToggled();
}

class TrackSkipped extends PlaybackEvent {
  const TrackSkipped({required this.isForward});
  final bool isForward;
}

class PositionSelected extends PlaybackEvent {
  const PositionSelected(this.positionSeconds);
  final double positionSeconds;
}

class CoverLoaded extends PlaybackEvent {
  const CoverLoaded(this.coverUrl, this.cover);
  final String coverUrl;
  final Uint8List? cover;
}
