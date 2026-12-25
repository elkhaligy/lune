import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paroles/ui/pages/player_screen/widgets/cover_art.dart';

// One transparent pixel.
final _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGNgYGBgAAAABQABpfZFQAAAAABJRU5ErkJggg==',
);

void main() {
  Widget art(bool hasCover, {bool isCalm = false}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: isCalm),
      child: Center(
        child: SizedBox.square(
          dimension: 200,
          child: CoverArt(cover: hasCover ? _pixel : null, isPlaying: true),
        ),
      ),
    ),
  );
  final note = find.byIcon(Icons.music_note_rounded);

  testWidgets('keeps the old cover while the new one comes', (tester) async {
    await tester.pumpWidget(art(false));
    await tester.pumpWidget(art(true));
    await tester.pump(const Duration(milliseconds: 200));
    expect(note, findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    await tester.pumpAndSettle();
    expect(note, findsNothing);
  });

  testWidgets('swaps at once with reduced motion', (tester) async {
    await tester.pumpWidget(art(false, isCalm: true));
    await tester.pumpWidget(art(true, isCalm: true));
    await tester.pump();
    await tester.pump();
    expect(note, findsNothing);
  });
}
