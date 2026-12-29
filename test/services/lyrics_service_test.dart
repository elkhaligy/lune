import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lune/core/app_failure.dart';
import 'package:lune/core/result.dart';
import 'package:lune/repositories/responses/lrclib_record_response.dart';
import 'package:lune/repositories/responses/translation_response.dart';
import 'package:lune/services/lyrics_service.dart';
import 'package:lune/services/thin_models/lyric_line_thin_model.dart';
import 'package:lune/services/thin_models/lyrics_thin_model.dart';
import 'package:lune/services/thin_models/track_thin_model.dart';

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

  test(
    'translates French, Russian and Arabic and persists detected language',
    () async {
      for (final (lang, line, english) in [
        ('fr', 'La pluie dessine', 'The rain draws'),
        ('ru', 'Ветер несёт голоса', 'The wind carries voices'),
        ('ar', 'يا ليل يا سهران', 'Oh sleepless night'),
      ]) {
        translator.respond = (text, target, source) =>
            TranslationResponse('$english\n', lang);
        final track = TrackThinModel(
          id: 'id-$lang',
          title: 'Title',
          artist: 'Artist',
          durationSeconds: 120,
        );
        final result = await service.translateLyrics(
          track,
          LyricsThinModel([LyricLineThinModel(line)]),
        );
        final lyrics = (result as Success<LyricsThinModel>).data;
        expect(lyrics.language, lang);
        expect(lyrics.lines.single.translation, english);
        expect((await service.loadStoredLyrics(track))?.language, lang);
      }
    },
  );

  test(
    'translates Russian and Arabic lines inside a mostly-English batch',
    () async {
      translator.respond = (text, target, source) {
        if (text.contains('Tell me why')) {
          return TranslationResponse(text, 'en');
        }
        if (text.contains('Я тебя')) {
          return const TranslationResponse('I will never forget you', 'ru');
        }
        if (text.contains('يا حبيبي')) {
          return const TranslationResponse('Oh my love', 'ar');
        }
        return TranslationResponse(text, 'en');
      };
      final result = await service.translateLyrics(
        wanted,
        const LyricsThinModel([
          LyricLineThinModel('Tell me why you go'),
          LyricLineThinModel('Я тебя никогда не забуду'),
          LyricLineThinModel('يا حبيبي تعال هنا'),
        ]),
      );
      final lyrics = (result as Success<LyricsThinModel>).data;
      expect(lyrics.lines.map((line) => line.translation), [
        '',
        'I will never forget you',
        'Oh my love',
      ]);
      expect(lyrics.language, isNotEmpty);
    },
  );

  test(
    'matches Russian ё/е and Arabic Alef/Ta-marbuta/tashkeel track names',
    () async {
      library.exact = const LrclibRecordResponse(
        trackName: 'Звезды',
        artistName: 'Певец',
        durationSeconds: 180,
        syncedLyrics: '[00:01.00] Небо',
      );
      final ruTrack = const TrackThinModel(
        id: 'ru',
        title: 'Звёзды',
        artist: 'Певец',
        durationSeconds: 180,
      );
      final ruResult = await service.findLyrics(ruTrack);
      expect(
        (ruResult as Success<LyricsThinModel>).data.lines.single.text,
        'Небо',
      );

      library.exact = const LrclibRecordResponse(
        trackName: 'انا والحياة',
        artistName: 'ليلي',
        durationSeconds: 200,
        syncedLyrics: '[00:01.00] يا ليل',
      );
      final arTrack = const TrackThinModel(
        id: 'ar',
        title: 'أَنَا وَالحَيَاه',
        artist: 'ليلى',
        durationSeconds: 200,
      );
      final arResult = await service.findLyrics(arTrack);
      expect(
        (arResult as Success<LyricsThinModel>).data.lines.single.text,
        'يا ليل',
      );
    },
  );
}
