import 'package:paroles/core/app_failure.dart';
import 'package:paroles/core/guard_request.dart';
import 'package:paroles/core/result.dart';
import 'package:paroles/repositories/lrclib_api_repository.dart';
import 'package:paroles/repositories/lyrics_local_repository.dart';
import 'package:paroles/repositories/translate_api_repository.dart';
import 'package:paroles/services/lyrics/batch_translation.dart';
import 'package:paroles/services/lyrics/lyrics_mapping.dart';
import 'package:paroles/services/lyrics/lyrics_matching.dart';
import 'package:paroles/services/lyrics/stored_lyrics_codec.dart';
import 'package:paroles/services/thin_models/lyric_line_thin_model.dart';
import 'package:paroles/services/thin_models/lyrics_thin_model.dart';
import 'package:paroles/services/thin_models/track_thin_model.dart';

const _targetLanguage = 'en';

/// Finds a track's lyrics, translates them and keeps them.
class LyricsService {
  const LyricsService(
    this._lrclibApiRepository,
    this._translateApiRepository,
    this._lyricsLocalRepository,
  );
  final LrclibApiRepository _lrclibApiRepository;
  final TranslateApiRepository _translateApiRepository;
  final LyricsLocalRepository _lyricsLocalRepository;

  Future<LyricsThinModel?> loadStoredLyrics(TrackThinModel track) async {
    final content = await _lyricsLocalRepository.read(track.id);
    return content == null ? null : decodeLyrics(content);
  }

  /// Fails with [NotFoundFailure] when the library has none.
  Future<Result<LyricsThinModel>> findLyrics(TrackThinModel track) async {
    final searchResult = await guardRequest(() => _findBestLyrics(track));
    switch (searchResult) {
      case Failure(:final failure):
        return Failure(failure);
      case Success(data: null):
        return const Failure(NotFoundFailure());
      case Success(data: final lyrics?):
        await _lyricsLocalRepository.write(track.id, encodeLyrics(lyrics));
        return Success(lyrics);
    }
  }

  Future<Result<LyricsThinModel>> translateLyrics(
    TrackThinModel track,
    LyricsThinModel lyrics,
  ) => guardRequest(() async {
    final translations = await translateInBatches(
      [for (final line in lyrics.lines) line.text],
      _targetLanguage,
      (text) => _translateApiRepository.translate(text, _targetLanguage),
    );
    final translated = LyricsThinModel(
      [
        for (var index = 0; index < lyrics.lines.length; index++)
          _withTranslation(lyrics.lines[index], translations[index]),
      ],
      isTimed: lyrics.isTimed,
      isTranslated: true,
    );
    await _lyricsLocalRepository.write(track.id, encodeLyrics(translated));
    return translated;
  });

  Future<LyricsThinModel?> _findBestLyrics(TrackThinModel track) async {
    final exactResponse = await _lrclibApiRepository.findExact(
      title: track.title,
      artist: track.artist,
      album: track.album,
      durationSeconds: track.durationSeconds.round(),
    );
    final exact = exactResponse == null
        ? null
        : usableLyrics(candidateFromResponse(exactResponse), track);
    if (exact != null && exact.isTimed) return exact;

    final responses = await _lrclibApiRepository.search(
      title: removeVersionFromTitle(track.title),
      artist: track.artist,
    );
    final searched = chooseBestLyrics(
      responses.map(candidateFromResponse).toList(),
      track,
    );
    if (searched != null && searched.isTimed) return searched;
    return exact ?? searched;
  }

  LyricLineThinModel _withTranslation(
    LyricLineThinModel line,
    String translation,
  ) => LyricLineThinModel(
    line.text,
    startSeconds: line.startSeconds,
    translation: translation,
    wordStarts: line.wordStarts,
    endSeconds: line.endSeconds,
  );
}
