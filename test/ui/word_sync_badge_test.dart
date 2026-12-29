import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lune/ui/pages/player_screen/widgets/word_sync_badge.dart';
import 'package:lune/ui/shared/theme/app_theme.dart';

void main() {
  testWidgets('shows combined word-timed and detected language pill', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme,
        home: const Scaffold(
          body: WordSyncBadge(isShown: true, language: 'ar'),
        ),
      ),
    );
    expect(find.text('Word by word'), findsOneWidget);
    expect(find.text('Arabic → EN'), findsOneWidget);
  });

  testWidgets(
    'shows language alone for line-timed songs and hides for English',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: appTheme,
          home: const Scaffold(
            body: WordSyncBadge(isShown: false, language: 'ru'),
          ),
        ),
      );
      expect(find.text('Word by word'), findsNothing);
      expect(find.text('Russian → EN'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          theme: appTheme,
          home: const Scaffold(
            body: WordSyncBadge(isShown: false, language: 'en'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final opacity = tester.widget<AnimatedOpacity>(
        find.byType(AnimatedOpacity),
      );
      expect(opacity.opacity, 0);
    },
  );
}
