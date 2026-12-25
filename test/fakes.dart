import 'dart:async';
import 'dart:typed_data';

import 'package:paroles/domain/lyrics.dart';
import 'package:paroles/domain/song_matching.dart';
import 'package:paroles/domain/track.dart';
import 'package:paroles/services/ports.dart';

const track = Track(
  id: 'song',
  title: 'Les Fenêtres',
  artist: 'Invented song',
  durationSeconds: 32,
);

const words = [
  ('La pluie dessine', 'The rain is drawing'),
  ('des rues sur la vitre', 'streets on the glass'),
  ('je compte les lumières', 'I count the lights'),
  ('une pour chaque fois', 'one for every time'),
  ('que tu n’es pas venu', "that you didn't come"),
  ('et la ville s’endort', 'and the city falls asleep'),
  ('sans me dire bonsoir', 'without saying goodnight'),
];

final storedLyrics = Lyrics([
  for (var index = 0; index < words.length; index++)
    LyricLine(
      words[index].$1,
      startSeconds: index * 4,
      translation: words[index].$2,
    ),
], isTranslated: true);

class FakePlayer implements MusicPlayer {
  final controller = StreamController<void>.broadcast();
  @override
  bool isRunning = true;
  @override
  bool isPlaying = true;
  @override
  Track? currentTrack = track;
  @override
  double positionSeconds = 0;
  final played = <double>[];

  @override
  Stream<void> get changes => controller.stream;
  @override
  void togglePlayback() => isPlaying = !isPlaying;
  final skipped = <int>[];
  @override
  void nextTrack() => skipped.add(1);
  @override
  void previousTrack() => skipped.add(-1);
  @override
  void playFrom(double seconds) {
    played.add(seconds);
    positionSeconds = seconds;
  }

  @override
  Future<void> dispose() => controller.close();
}

class FakeStorage implements LyricsStorage {
  FakeStorage(this.lyrics);
  Lyrics? lyrics;
  @override
  Future<Lyrics?> load(Track track) async => lyrics;
  @override
  Future<void> save(Track track, Lyrics lyrics) async => this.lyrics = lyrics;
}

class FakeLibrary implements LyricsLibrary {
  @override
  Future<LyricsCandidate?> findExact(Track track) async => null;
  @override
  Future<List<LyricsCandidate>> search(String title, String artist) async => [];
}

class FakeTranslator implements TextTranslator {
  FakeTranslator(this.answer);
  final String Function(String) answer;
  @override
  Future<TranslatedText> translate(String text, String language) async =>
      TranslatedText(answer(text), 'fr');
}

class FakeCovers implements CoverLibrary {
  @override
  Future<Uint8List> load(String coverUrl) async =>
      throw const ServiceUnavailable('no cover');
}
