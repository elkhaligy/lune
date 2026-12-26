import 'dart:io';

import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:lune/repositories/cover_api_repository.dart';
import 'package:lune/repositories/cover_local_repository.dart';
import 'package:lune/repositories/export_local_repository.dart';
import 'package:lune/repositories/lrclib_api_repository.dart';
import 'package:lune/repositories/lyrics_local_repository.dart';
import 'package:lune/repositories/mpris_player_repository.dart';
import 'package:lune/repositories/player_repository.dart';
import 'package:lune/repositories/saved_words_local_repository.dart';
import 'package:lune/repositories/smtc_player_repository.dart';
import 'package:lune/repositories/storage_folder.dart';
import 'package:lune/repositories/translate_api_repository.dart';
import 'package:lune/repositories/unsupported_player_repository.dart';
import 'package:lune/services/cover_service.dart';
import 'package:lune/services/lyrics_service.dart';
import 'package:lune/services/playback_service.dart';
import 'package:lune/services/singing_service.dart';
import 'package:lune/services/word_service.dart';
import 'package:lune/ui/pages/player_screen/blocs/lyrics/lyrics_bloc.dart';
import 'package:lune/ui/pages/player_screen/blocs/playback/playback_bloc.dart';
import 'package:lune/ui/pages/player_screen/blocs/words/words_bloc.dart';

final getIt = GetIt.instance;

/// Tests pass their own repositories in place of the real ones.
void setupServiceLocator({
  PlayerRepository? playerRepository,
  LrclibApiRepository? lrclibApiRepository,
  TranslateApiRepository? translateApiRepository,
  LyricsLocalRepository? lyricsLocalRepository,
  CoverApiRepository? coverApiRepository,
  CoverLocalRepository? coverLocalRepository,
  SavedWordsLocalRepository? savedWordsLocalRepository,
  ExportLocalRepository? exportLocalRepository,
}) {
  final client = http.Client();
  final folder = defaultStorageFolder();
  getIt
    ..registerLazySingleton<PlayerRepository>(
      () =>
          playerRepository ??
          (Platform.isLinux
              ? MprisPlayerRepository()
              : Platform.isWindows
              ? SmtcPlayerRepository()
              : UnsupportedPlayerRepository()),
    )
    ..registerLazySingleton(
      () => lrclibApiRepository ?? LrclibApiRepository(client),
    )
    ..registerLazySingleton(
      () => translateApiRepository ?? TranslateApiRepository(client),
    )
    ..registerLazySingleton(
      () => lyricsLocalRepository ?? LyricsLocalRepository(folder),
    )
    ..registerLazySingleton(
      () => coverApiRepository ?? CoverApiRepository(client),
    )
    ..registerLazySingleton(
      () =>
          coverLocalRepository ??
          CoverLocalRepository(Directory(path.join(folder.path, 'covers'))),
    )
    ..registerLazySingleton(
      () =>
          savedWordsLocalRepository ??
          SavedWordsLocalRepository(defaultDataFolder()),
    )
    ..registerLazySingleton(
      () =>
          exportLocalRepository ?? ExportLocalRepository(defaultExportFolder()),
    )
    ..registerLazySingleton(() => WordService(getIt(), getIt(), getIt()))
    ..registerFactory(
      () => WordsBloc(wordService: getIt(), playbackService: getIt()),
    )
    ..registerLazySingleton(() => PlaybackService(getIt()))
    ..registerLazySingleton(() => CoverService(getIt(), getIt(), getIt()))
    ..registerLazySingleton(() => LyricsService(getIt(), getIt(), getIt()))
    ..registerLazySingleton(SingingService.new)
    ..registerFactory(
      () => PlaybackBloc(playbackService: getIt(), coverService: getIt()),
    )
    ..registerFactory(
      () => LyricsBloc(
        playbackService: getIt(),
        lyricsService: getIt(),
        singingService: getIt(),
      ),
    );
}
