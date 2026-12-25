sealed class WordsEvent {
  const WordsEvent();
}

final class WordsStarted extends WordsEvent {
  const WordsStarted();
}

final class WordsWordTapped extends WordsEvent {
  const WordsWordTapped(this.token);
  final String token; // as it stands in the line
}

final class WordsSaveToggled extends WordsEvent {
  const WordsSaveToggled();
}

final class WordsLookupClosed extends WordsEvent {
  const WordsLookupClosed();
}

final class WordsSongChanged extends WordsEvent {
  const WordsSongChanged();
}
