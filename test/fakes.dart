import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:lune/repositories/cover_api_repository.dart';
import 'package:lune/repositories/cover_local_repository.dart';
import 'package:lune/repositories/export_local_repository.dart';
import 'package:lune/repositories/lrclib_api_repository.dart';
import 'package:lune/repositories/lyrics_local_repository.dart';
import 'package:lune/repositories/player_repository.dart';
import 'package:lune/repositories/responses/lrclib_record_response.dart';
import 'package:lune/repositories/responses/player_track_response.dart';
import 'package:lune/repositories/responses/translation_response.dart';
import 'package:lune/repositories/saved_words_local_repository.dart';
import 'package:lune/repositories/translate_api_repository.dart';
import 'package:lune/services/lyrics/stored_lyrics_codec.dart';
import 'package:lune/services/thin_models/lyric_line_thin_model.dart';
import 'package:lune/services/thin_models/lyrics_thin_model.dart';
import 'package:lune/services/thin_models/word_start_thin_model.dart';

const track = PlayerTrackResponse(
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

final storedLyrics = LyricsThinModel(
  [
    for (var index = 0; index < words.length; index++)
      LyricLineThinModel(
        words[index].$1,
        startSeconds: index * 4,
        translation: words[index].$2,
        wordStarts: [WordStartThinModel(0, index * 4)],
      ),
  ],
  isTimed: true,
  isTranslated: true,
);

class FakePlayerRepository implements PlayerRepository {
  final controller = StreamController<void>.broadcast();
  @override
  bool isRunning = true;
  @override
  bool isPlaying = true;
  @override
  PlayerTrackResponse? currentTrack = track;
  @override
  double positionSeconds = 0;
  @override
  double volume = .5;
  final played = <double>[];
  final skipped = <int>[];

  @override
  Stream<void> get changes => controller.stream;
  @override
  Future<Uint8List?> readCover(String coverUrl) async => null;
  @override
  void togglePlayback() => isPlaying = !isPlaying;
  @override
  void nextTrack() => skipped.add(1);
  @override
  void setVolume(double newVolume) => volume = newVolume;
  @override
  void previousTrack() => skipped.add(-1);
  @override
  void playFrom(double seconds) {
    played.add(seconds);
    positionSeconds = seconds;
  }
}

class FakeLrclibApiRepository implements LrclibApiRepository {
  LrclibRecordResponse? exact;
  Object? error;

  @override
  Future<LrclibRecordResponse?> findExact({
    required String title,
    required String artist,
    required String album,
    required int durationSeconds,
  }) async {
    if (error != null) throw error!;
    return exact;
  }

  @override
  Future<List<LrclibRecordResponse>> search({
    required String title,
    required String artist,
  }) async => const [];
}

class FakeTranslateApiRepository implements TranslateApiRepository {
  FakeTranslateApiRepository([this.answer, this.respond]);
  String Function(String)? answer;
  TranslationResponse Function(
    String text,
    String targetLanguage,
    String sourceLanguage,
  )?
  respond;
  final calls =
      <({String text, String targetLanguage, String sourceLanguage})>[];

  @override
  Future<TranslationResponse> translate(
    String text,
    String language, {
    String sourceLanguage = 'auto',
  }) async {
    calls.add((
      text: text,
      targetLanguage: language,
      sourceLanguage: sourceLanguage,
    ));
    if (respond case final respond?) {
      return respond(text, language, sourceLanguage);
    }
    return TranslationResponse(answer?.call(text) ?? text, 'fr');
  }
}

class FakeLyricsLocalRepository implements LyricsLocalRepository {
  FakeLyricsLocalRepository([LyricsThinModel? lyrics])
    : content = lyrics == null ? null : encodeLyrics(lyrics);
  String? content;

  @override
  Future<String?> read(String trackId) async => content;
  @override
  Future<void> write(String trackId, String content) async =>
      this.content = content;
}

class FakeCoverApiRepository implements CoverApiRepository {
  FakeCoverApiRepository([this.bytes]);
  final Uint8List? bytes;

  @override
  Future<Uint8List> download(String coverUrl) async =>
      bytes ?? (throw const FormatException('no cover'));
}

class FakeCoverLocalRepository implements CoverLocalRepository {
  @override
  Future<Uint8List?> read(String coverUrl) async => null;
  @override
  Future<void> write(String coverUrl, Uint8List bytes) async {}
}

class FakeSavedWordsLocalRepository implements SavedWordsLocalRepository {
  String? content;

  @override
  Future<String?> read() async => content;
  @override
  Future<void> write(String content) async => this.content = content;
}

class FakeExportLocalRepository implements ExportLocalRepository {
  String? content;
  bool fails = false;

  @override
  Future<String> write(String name, String extension, String content) async {
    if (fails) throw const FileSystemException('read only');
    this.content = content;
    return '/exports/$name.$extension';
  }
}
