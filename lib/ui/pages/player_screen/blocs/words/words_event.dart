sealed class WordsEvent {
  const WordsEvent();
}

final class WordsStarted extends WordsEvent {
  const WordsStarted();
}

final class WordsWordTapped extends WordsEvent {
  const WordsWordTapped(this.token, {required this.pausesSong});
  final String token; // as it stands in the line
  final bool pausesSong;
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
