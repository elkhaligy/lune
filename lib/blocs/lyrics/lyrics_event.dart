import '../../services/lyrics_loader.dart';

sealed class LyricsEvent {
  const LyricsEvent();
}

class TrackChanged extends LyricsEvent {
  const TrackChanged();
}

class LyricsUpdated extends LyricsEvent {
  const LyricsUpdated(this.trackId, this.update);
  final String trackId;
  final LoadingUpdate update;
}

class PositionMoved extends LyricsEvent {
  const PositionMoved();
}

class LineSelected extends LyricsEvent {
  const LineSelected(this.index);
  final int index;
}

/// Move this many lines from the current one.
class LineStepped extends LyricsEvent {
  const LineStepped(this.offset);
  final int offset;
}

class LoopToggled extends LyricsEvent {
  const LoopToggled();
}

class TranslationToggled extends LyricsEvent {
  const TranslationToggled();
}

class RetryRequested extends LyricsEvent {
  const RetryRequested();
}
