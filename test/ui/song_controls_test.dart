import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lune/ui/pages/player_screen/widgets/song_controls.dart';

void main() {
  testWidgets('each button does its job, and the sweep ends', (tester) async {
    final pressed = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SongControls(
            isPlaying: false,
            onPlay: () => pressed.add('play'),
            onPrevious: () => pressed.add('previous'),
            onNext: () => pressed.add('next'),
          ),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Previous song'));
    await tester.tap(find.bySemanticsLabel('Play'));
    await tester.tap(find.bySemanticsLabel('Next song'));
    // A paused moon holds still once the shadow has passed.
    await tester.pumpAndSettle();
    expect(pressed, ['previous', 'play', 'next']);
    expect(find.byType(Tooltip), findsNothing);
  });
}
