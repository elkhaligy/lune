sealed class LyricsEvent {
  const LyricsEvent();
}

/// Events that load the lyrics share one handler, so they can't race.
sealed class LyricsLoadRequested extends LyricsEvent {
  const LyricsLoadRequested();
}

final class LyricsSongChanged extends LyricsLoadRequested {
  const LyricsSongChanged();
}

final class LyricsRetryRequested extends LyricsLoadRequested {
  const LyricsRetryRequested();
}

final class LyricsPositionTicked extends LyricsEvent {
  const LyricsPositionTicked();
}

/// A new frame: the current line and how much of it is sung.
final class LyricsGlowTicked extends LyricsEvent {
  const LyricsGlowTicked();
}

final class LyricsLineSelected extends LyricsEvent {
  const LyricsLineSelected(this.lineIndex);
  final int lineIndex;
}

/// Move this many lines from the current one.
final class LyricsLineStepped extends LyricsEvent {
  const LyricsLineStepped(this.offset);
  final int offset;
}

final class LyricsLoopToggled extends LyricsEvent {
  const LyricsLoopToggled();
}

final class LyricsTranslationToggled extends LyricsEvent {
  const LyricsTranslationToggled();
}
