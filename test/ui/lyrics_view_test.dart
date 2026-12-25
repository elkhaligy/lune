import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paroles/ui/pages/player_screen/widgets/lyrics_view.dart';

import '../fakes.dart';

void main() {
  testWidgets('offers to sync after scrolling, until pressed', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LyricsView(
            lyrics: storedLyrics,
            currentLineIndex: 1,
            lineProgress: ValueNotifier(0),
            showsTranslation: true,
            onLineSelected: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final sync = find.text('Sync').hitTestable();
    expect(sync, findsNothing);

    final scroll = tester.state<ScrollableState>(find.byType(Scrollable));
    final followed = scroll.position.pixels;
    final pointer = TestPointer(1, PointerDeviceKind.mouse)
      ..hover(tester.getCenter(find.byType(LyricsView)));
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, 120)));
    await tester.pumpAndSettle();
    expect(scroll.position.pixels, closeTo(followed + 120, 1));
    expect(sync, findsOneWidget);

    await tester.tap(sync);
    await tester.pumpAndSettle();
    expect(scroll.position.pixels, closeTo(followed, 1));
    expect(sync, findsNothing);
  });
}
