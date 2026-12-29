// Renders the window to build/preview_*.png. Run: flutter test test/screenshot_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lune/app/lune_app.dart';
import 'package:lune/app/service_locator.dart';
import 'package:lune/repositories/responses/player_track_response.dart';
import 'package:lune/ui/shared/widgets/window_bar.dart';

import 'fakes.dart';

Future<Uint8List> paintCover() async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  void rect(Rect area, List<Color> colors) => canvas.drawRect(
    area,
    Paint()
      ..shader = ui.Gradient.linear(area.topCenter, area.bottomCenter, colors, [
        for (var i = 0; i < colors.length; i++) i / (colors.length - 1),
      ]),
  );
  rect(const Rect.fromLTWH(0, 0, 600, 420), const [
    Color(0xFF171443),
    Color(0xFF4B2A78),
    Color(0xFFC2487A),
    Color(0xFFFF8F5E),
    Color(0xFFFFD59A),
  ]);
  canvas.drawCircle(
    const Offset(380, 330),
    90,
    Paint()..color = const Color(0xFFFFE2B0),
  );
  rect(const Rect.fromLTWH(0, 400, 600, 200), const [
    Color(0xFFE2708A),
    Color(0xFF4A2A6E),
    Color(0xFF100D30),
  ]);
  canvas.drawRect(
    const Rect.fromLTWH(100, 290, 75, 130),
    Paint()..color = const Color(0xFF140C2B),
  );
  canvas.drawRect(
    const Rect.fromLTWH(125, 320, 24, 30),
    Paint()..color = const Color(0xFFFFD477),
  );
  final image = await recorder.endRecording().toImage(600, 600);
  return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer
      .asUint8List();
}

Future<void> loadFonts() async {
  for (final family in ['Jakarta']) {
    final loader = FontLoader(family)
      ..addFont(rootBundle.load('assets/fonts/$family.ttf'));
    await loader.load();
  }
  await (FontLoader('IBM Plex Sans Arabic')
        ..addFont(rootBundle.load('assets/fonts/IBMPlexSansArabic-Regular.ttf'))
        ..addFont(rootBundle.load('assets/fonts/IBMPlexSansArabic-Bold.ttf')))
      .load();
  final icons = File(
    '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  await (FontLoader(
    'MaterialIcons',
  )..addFont(Future.value(icons.readAsBytesSync().buffer.asByteData()))).load();
}

void main() {
  for (final (name, size) in [
    ('wide', const Size(900, 700)),
    ('narrow', const Size(420, 760)),
    ('large', const Size(2000, 1050)),
  ]) {
    testWidgets('renders the $name window', (tester) async {
      // Real soft shadows, rather than the solid blocks tests draw.
      debugDisableShadows = false;
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final bytes = (await tester.runAsync(() async {
        await loadFonts();
        return paintCover();
      }))!;
      final player = FakePlayerRepository()
        ..currentTrack = const PlayerTrackResponse(
          id: 'song',
          title: 'Les Fenêtres',
          artist: 'Invented song',
          durationSeconds: 32,
          coverUrl: 'https://example.test/cover',
        )
        ..positionSeconds = 14;
      await getIt.reset();
      setupServiceLocator(
        playerRepository: player,
        lrclibApiRepository: FakeLrclibApiRepository(),
        translateApiRepository: FakeTranslateApiRepository(),
        lyricsLocalRepository: FakeLyricsLocalRepository(storedLyrics),
        coverApiRepository: FakeCoverApiRepository(bytes),
        coverLocalRepository: FakeCoverLocalRepository(),
        savedWordsLocalRepository: FakeSavedWordsLocalRepository(),
        exportLocalRepository: FakeExportLocalRepository(),
      );
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: LuneApp(
            windowBar: (songId, actions) =>
                WindowBar(songId: songId, actions: actions),
          ),
        ),
      );
      // Images decode outside the test's clock.
      for (var round = 0; round < 8; round++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pump(const Duration(milliseconds: 500));
      }
      expect(tester.takeException(), isNull);
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage();
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('build/preview_$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
      });
      await tester.pumpWidget(const SizedBox());
      debugDisableShadows = true; // as the test framework expects it back
    });
  }
}
