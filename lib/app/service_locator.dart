import 'dart:io';

import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:paroles/repositories/cover_api_repository.dart';
import 'package:paroles/repositories/cover_local_repository.dart';
import 'package:paroles/repositories/export_local_repository.dart';
import 'package:paroles/repositories/lrclib_api_repository.dart';
import 'package:paroles/repositories/lyrics_local_repository.dart';
import 'package:paroles/repositories/mpris_player_repository.dart';
import 'package:paroles/repositories/player_repository.dart';
import 'package:paroles/repositories/saved_words_local_repository.dart';
import 'package:paroles/repositories/storage_folder.dart';
import 'package:paroles/repositories/translate_api_repository.dart';
import 'package:paroles/repositories/unsupported_player_repository.dart';
import 'package:paroles/services/cover_service.dart';
import 'package:paroles/services/lyrics_service.dart';
import 'package:paroles/services/playback_service.dart';
import 'package:paroles/services/singing_service.dart';
import 'package:paroles/services/word_service.dart';
import 'package:paroles/ui/pages/player_screen/blocs/lyrics/lyrics_bloc.dart';
import 'package:paroles/ui/pages/player_screen/blocs/playback/playback_bloc.dart';
import 'package:paroles/ui/pages/player_screen/blocs/words/words_bloc.dart';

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
    ..registerLazySingleton(() => CoverService(getIt(), getIt()))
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
