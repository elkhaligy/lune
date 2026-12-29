import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lune/ui/pages/player_screen/widgets/lyric_line_view.dart';
import 'package:lune/ui/pages/player_screen/widgets/sung_text.dart';
import 'package:lune/ui/shared/theme/app_colors.dart';
import 'package:lune/ui/shared/theme/app_theme.dart';

import '../screenshot_test.dart';

double _meanLuma(
  ByteData bytes,
  int width, {
  required int left,
  required int right,
  required int top,
  required int bottom,
}) {
  var sum = 0.0;
  var count = 0;
  for (var y = top; y < bottom; y++) {
    for (var x = left; x < right; x++) {
      final i = (y * width + x) * 4;
      final r = bytes.getUint8(i);
      final g = bytes.getUint8(i + 1);
      final b = bytes.getUint8(i + 2);
      sum += (r + g + b) / 3;
      count++;
    }
  }
  return count == 0 ? 0 : sum / count;
}

void main() {
  testWidgets(
    'Arabic RTL fill and glow sweep right-to-left across wrapped rows',
    (tester) async {
      debugDisableShadows = false;
      try {
        await tester.runAsync(loadFonts);

        final progress = ValueNotifier(0.20);
        final key = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            theme: appTheme,
            home: Scaffold(
              backgroundColor: AppColors.night,
              body: Center(
                child: RepaintBoundary(
                  key: key,
                  child: Container(
                    width: 420,
                    color: AppColors.night,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 20,
                    ),
                    child: SungText(
                      text: 'الريح بتكتب أسامينا على شباك القمر البعيد',
                      progress: progress,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        Future<({ByteData bytes, int width, int height})> capture() async =>
            (await tester.runAsync(() async {
              final boundary =
                  key.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary;
              final image = await boundary.toImage();
              final bytes = (await image.toByteData(
                format: ui.ImageByteFormat.rawRgba,
              ))!;
              return (bytes: bytes, width: image.width, height: image.height);
            }))!;

        // Early in the line (20%): right half of row 0 is brighter than left half.
        final early = await capture();
        final earlyRight = _meanLuma(
          early.bytes,
          early.width,
          left: early.width ~/ 2,
          right: early.width - 40,
          top: 15,
          bottom: 65,
        );
        final earlyLeft = _meanLuma(
          early.bytes,
          early.width,
          left: 40,
          right: early.width ~/ 2,
          top: 15,
          bottom: 65,
        );
        expect(earlyRight, greaterThan(earlyLeft));

        // Later on row 0 (65%): the light has swept leftward across row 0.
        progress.value = 0.65;
        await tester.pump();
        final mid = await capture();
        final midLeft = _meanLuma(
          mid.bytes,
          mid.width,
          left: 40,
          right: mid.width ~/ 2,
          top: 15,
          bottom: 65,
        );
        expect(midLeft, greaterThan(earlyLeft));

        // Near the end (92%): the light wraps onto row 1 starting from the right.
        final earlyRow1Right = _meanLuma(
          early.bytes,
          early.width,
          left: early.width ~/ 2,
          right: early.width - 40,
          top: 65,
          bottom: early.height - 15,
        );
        progress.value = 0.92;
        await tester.pump();
        final late = await capture();
        final lateRow1Right = _meanLuma(
          late.bytes,
          late.width,
          left: late.width ~/ 2,
          right: late.width - 40,
          top: 65,
          bottom: late.height - 15,
        );
        expect(lateRow1Right, greaterThan(earlyRow1Right));
      } finally {
        debugDisableShadows = true;
      }
    },
  );

  testWidgets('Arabic line aligns right and picks tapped Arabic words', (
    tester,
  ) async {
    await tester.runAsync(loadFonts);
    final picked = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme,
        home: Scaffold(
          body: SizedBox(
            width: 500,
            child: LyricLineView(
              text: 'يا ليل يا عين',
              translation: 'Oh night, oh eye',
              distance: 0,
              progress: null,
              isSung: true,
              showsTranslation: true,
              onSelected: () {},
              onWordTapped: (token, _, pausesSong) =>
                  picked.add('$token $pausesSong'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final scale = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
    expect(scale.alignment, Alignment.centerRight);

    final translation = tester.widget<Text>(find.text('Oh night, oh eye'));
    expect(translation.textAlign, TextAlign.right);
    expect(translation.textDirection, TextDirection.ltr);

    // Tap near the right edge of the Arabic line where the first word ("يا") sits.
    final paintBox = tester.getRect(find.byType(CustomPaint).last);
    await tester.tapAt(Offset(paintBox.right - 10, paintBox.top + 22));
    expect(picked, ['يا true']);
  });
}
