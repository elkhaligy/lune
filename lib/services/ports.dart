/// What the app needs from the outside world. The repositories folder provides it.
library;

import 'dart:typed_data';

import '../domain/lyrics.dart';
import '../domain/song_matching.dart';
import '../domain/track.dart';

/// A service could not be reached or sent an unusable answer.
class ServiceUnavailable implements Exception {
  const ServiceUnavailable(this.reason);
  final String reason;
  @override
  String toString() => 'ServiceUnavailable: $reason';
}

class TranslatedText {
  const TranslatedText(this.text, this.sourceLanguage);
  final String text;
  final String sourceLanguage; // detected, such as "fr"
}

abstract interface class MusicPlayer {
  bool get isRunning;
  bool get isPlaying;
  Track? get currentTrack;
  double get positionSeconds;

  /// Fires when the track, play state or position jumps.
  Stream<void> get changes;

  void togglePlayback();
  void nextTrack();
  void previousTrack();
  void playFrom(double positionSeconds);
  Future<void> dispose();
}

/// Both methods may throw [ServiceUnavailable].
abstract interface class LyricsLibrary {
  Future<LyricsCandidate?> findExact(Track track);
  Future<List<LyricsCandidate>> search(String title, String artist);
}

/// May throw [ServiceUnavailable].
abstract interface class TextTranslator {
  Future<TranslatedText> translate(String text, String targetLanguage);
}

/// Never throws: lyrics that can't be read or saved are simply not stored.
abstract interface class LyricsStorage {
  Future<Lyrics?> load(Track track);
  Future<void> save(Track track, Lyrics lyrics);
}

/// May throw [ServiceUnavailable].
abstract interface class CoverLibrary {
  Future<Uint8List> load(String coverUrl);
}
