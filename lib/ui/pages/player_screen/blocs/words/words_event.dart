sealed class WordsEvent {
  const WordsEvent();
}

final class WordsStarted extends WordsEvent {
  const WordsStarted();
}

final class WordsWordTapped extends WordsEvent {
  const WordsWordTapped(
    this.token, {
    required this.pausesSong,
    this.line = '',
    this.language = '',
  });
  final String line; // the line it was picked from
  final String language; // detected song language, such as "fr", "ru", "ar"
  final String token; // as it stands in the line
  final bool pausesSong;
}

final class WordsSaveToggled extends WordsEvent {
  const WordsSaveToggled();
}

final class WordsWordForgotten extends WordsEvent {
  const WordsWordForgotten(this.word);
  final String word;
}

final class WordsExportRequested extends WordsEvent {
  const WordsExportRequested();
}

final class WordsLookupClosed extends WordsEvent {
  const WordsLookupClosed();
}

/// The reader chose to hear a line, so the song is already being played.
final class WordsLineSelected extends WordsEvent {
  const WordsLineSelected();
}

final class WordsSongChanged extends WordsEvent {
  const WordsSongChanged();
}
