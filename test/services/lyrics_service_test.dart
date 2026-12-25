import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:paroles/core/app_failure.dart';
import 'package:paroles/core/result.dart';
import 'package:paroles/repositories/responses/lrclib_record_response.dart';
import 'package:paroles/services/lyrics_service.dart';
import 'package:paroles/services/thin_models/lyric_line_thin_model.dart';
import 'package:paroles/services/thin_models/lyrics_thin_model.dart';
import 'package:paroles/services/thin_models/track_thin_model.dart';

import '../fakes.dart';

const wanted = TrackThinModel(
  id: 'id',
  title: 'Été',
  artist: 'Zoé',
  durationSeconds: 200,
);

void main() {
  late FakeLrclibApiRepository library;
  late FakeTranslateApiRepository translator;
  late FakeLyricsLocalRepository storage;
  late LyricsService service;

  setUp(() {
    library = FakeLrclibApiRepository();
    translator = FakeTranslateApiRepository();
    storage = FakeLyricsLocalRepository();
    service = LyricsService(library, translator, storage);
  });

  test('finds timed lyrics and keeps them', () async {
    library.exact = const LrclibRecordResponse(
      trackName: 'ete',
      artistName: 'ZOE',
      durationSeconds: 201,
      syncedLyrics: '[00:02.00] Deux\n[00:01.00] Un',
    );
    final result = await service.findLyrics(wanted);
    final lyrics = (result as Success<LyricsThinModel>).data;
    expect(lyrics.lines.map((line) => line.text), ['Un', 'Deux']);
    expect(await service.loadStoredLyrics(wanted), lyrics);
  });

  test('says when there are none', () async {
    final result = await service.findLyrics(wanted);
    expect(
      (result as Failure<LyricsThinModel>).failure,
      const NotFoundFailure(),
    );
  });

  test('says when the library cannot be reached', () async {
    library.error = const SocketException('offline');
    final result = await service.findLyrics(wanted);
    expect(
      (result as Failure<LyricsThinModel>).failure,
      const NetworkFailure(),
    );
  });

  test('splits batches when the translator merges lines', () async {
    translator.answer = (text) => 'x${text.replaceAll('\n', ' ')}';
    final result = await service.translateLyrics(
      wanted,
      const LyricsThinModel([
        LyricLineThinModel('un'),
        LyricLineThinModel('deux'),
      ]),
    );
    expect(
      (result as Success<LyricsThinModel>).data.lines.map(
        (line) => line.translation,
      ),
      ['xun', 'xdeux'],
    );
  });
}
