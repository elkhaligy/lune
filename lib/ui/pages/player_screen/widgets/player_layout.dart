import 'dart:math';

import 'package:flutter/material.dart';
import 'package:paroles/ui/pages/player_screen/widgets/lyrics_panel.dart';
import 'package:paroles/ui/pages/player_screen/widgets/song_panel.dart';

const _narrowWidth = 600.0;
const _largeWidth = 1200.0;

/// Places the song and its lyrics for the width of the window.
class PlayerLayout extends StatelessWidget {
  const PlayerLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth < _narrowWidth) return _narrow();
        if (box.maxWidth >= _largeWidth) return _large(context, box.biggest);
        return _medium(box);
      },
    );
  }

  Widget _narrow() => const Padding(
    padding: EdgeInsets.fromLTRB(24, 16, 24, 0),
    child: Column(
      children: [
        SongPanel(coverSize: 160),
        Expanded(child: LyricsPanel()),
      ],
    ),
  );

  Widget _medium(BoxConstraints box) => Padding(
    padding: const EdgeInsets.only(left: 36),
    child: Row(
      spacing: 36,
      children: [
        SizedBox(
          width: (box.maxWidth * .38).clamp(240, 440),
          child: Center(
            child: SingleChildScrollView(
              // The cover throws its shadow past the panel.
              clipBehavior: Clip.none,
              padding: const EdgeInsets.symmetric(vertical: 24),
              // Leaves room for the title and buttons in a low window.
              child: SongPanel(coverSize: box.maxHeight - 350),
            ),
          ),
        ),
        const Expanded(child: LyricsPanel()),
      ],
    ),
  );

  /// Cover and lyrics centred as one group, with type to match.
  Widget _large(BuildContext context, Size size) {
    final scale = min(size.width / 1100, size.height / 560).clamp(1.0, 1.8);
    return MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: size.width * .06,
        children: [
          SizedBox(
            width: (size.width * .325).clamp(360, 640),
            child: Center(
              child: SingleChildScrollView(
                clipBehavior: Clip.none,
                child: SongPanel(coverSize: size.height - 370 - 40 * scale),
              ),
            ),
          ),
          SizedBox(width: size.width * .48, child: const LyricsPanel()),
        ],
      ),
    );
  }
}
