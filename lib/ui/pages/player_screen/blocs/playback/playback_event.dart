sealed class PlaybackEvent {
  const PlaybackEvent();
}

final class PlaybackPlayerChanged extends PlaybackEvent {
  const PlaybackPlayerChanged();
}

final class PlaybackCoverRequested extends PlaybackEvent {
  const PlaybackCoverRequested(this.coverUrl);
  final String coverUrl;
}

final class PlaybackPositionTicked extends PlaybackEvent {
  const PlaybackPositionTicked();
}

final class PlaybackToggled extends PlaybackEvent {
  const PlaybackToggled();
}

final class PlaybackTrackSkipped extends PlaybackEvent {
  const PlaybackTrackSkipped({required this.isForward});
  final bool isForward;
}

final class PlaybackVolumeChanged extends PlaybackEvent {
  const PlaybackVolumeChanged(this.change);
  final double change; // of the whole range, which is 1
}

final class PlaybackPositionSelected extends PlaybackEvent {
  const PlaybackPositionSelected(this.positionSeconds);
  final double positionSeconds;
}
