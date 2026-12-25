import '../domain/lyrics.dart';
import '../domain/track.dart';
import 'lyrics_finder.dart';
import 'lyrics_translator.dart';
import 'ports.dart';

enum LoadingStep {
  searching,
  notFound,
  libraryUnavailable,
  found,
  translated,
  translationFailed,
}

class LoadingUpdate {
  const LoadingUpdate(this.step, [this.lyrics]);
  final LoadingStep step;
  final Lyrics? lyrics; // set for found, translated and translationFailed
}

/// Track in, one update per completed step out: storage, then finding, then translating.
class LyricsLoader {
  const LyricsLoader(this._storage, this._finder, this._translator);
  final LyricsStorage _storage;
  final LyricsFinder _finder;
  final LyricsTranslator _translator;

  Stream<LoadingUpdate> load(Track track) async* {
    var lyrics = await _storage.load(track);
    if (lyrics == null) {
      yield const LoadingUpdate(LoadingStep.searching);
      try {
        lyrics = await _finder.find(track);
      } on ServiceUnavailable {
        yield const LoadingUpdate(LoadingStep.libraryUnavailable);
        return;
      }
      if (lyrics == null) {
        yield const LoadingUpdate(LoadingStep.notFound);
        return;
      }
      await _storage.save(track, lyrics);
    }
    yield LoadingUpdate(LoadingStep.found, lyrics);
    if (lyrics.isTranslated) return;
    try {
      final translated = await _translator.translate(lyrics);
      await _storage.save(track, translated);
      yield LoadingUpdate(LoadingStep.translated, translated);
    } on ServiceUnavailable {
      yield LoadingUpdate(LoadingStep.translationFailed, lyrics);
    }
  }
}
