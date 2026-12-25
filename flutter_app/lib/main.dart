import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:window_manager/window_manager.dart';

import 'blocs/lyrics/lyrics_bloc.dart';
import 'blocs/playback/playback_bloc.dart';
import 'repositories/google_text_translator.dart';
import 'repositories/lrclib_library.dart';
import 'repositories/lyrics_file_storage.dart';
import 'repositories/mpris_spotify_player.dart';
import 'repositories/spotify_cover_library.dart';
import 'repositories/storage_folder.dart';
import 'repositories/unsupported_player.dart';
import 'services/lyrics_finder.dart';
import 'services/lyrics_loader.dart';
import 'services/lyrics_translator.dart';
import 'services/ports.dart';
import 'ui/player_page.dart';
import 'ui/theme.dart';
import 'ui/window_bar.dart';
import 'ui/window_frame.dart';

const _targetLanguage = 'en';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();
  await windowManager.waitUntilReadyToShow(
    WindowOptions(
      // On Linux the runner does this, and keeps the shadow.
      titleBarStyle: Platform.isLinux ? null : TitleBarStyle.hidden,
      windowButtonVisibility: false,
      minimumSize: const Size(380, 560),
    ),
    windowManager.show,
  );
  final client = http.Client();
  final folder = defaultStorageFolder();
  final MusicPlayer player = Platform.isLinux
      ? MprisSpotifyPlayer()
      : UnsupportedPlayer();
  final loader = LyricsLoader(
    LyricsFileStorage(folder),
    LyricsFinder(LrclibLibrary(client)),
    LyricsTranslator(GoogleTextTranslator(client), _targetLanguage),
  );
  final covers = SpotifyCoverLibrary(
    client,
    Directory(path.join(folder.path, 'covers')),
  );
  runApp(
    ParolesApp(
      player: player,
      loader: loader,
      covers: covers,
      windowBar: const WindowBar(),
    ),
  );
}

class ParolesApp extends StatelessWidget {
  const ParolesApp({
    super.key,
    required this.player,
    required this.loader,
    required this.covers,
    this.windowBar,
  });

  final Widget? windowBar;

  final MusicPlayer player;
  final LyricsLoader loader;
  final CoverLibrary covers;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => PlaybackBloc(player, covers)),
        BlocProvider(create: (_) => LyricsBloc(player, loader)),
      ],
      child: MaterialApp(
        title: 'Paroles',
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        builder: (context, child) =>
            windowBar == null ? child! : WindowFrame(child: child!),
        home: PlayerPage(windowBar: windowBar),
      ),
    );
  }
}
