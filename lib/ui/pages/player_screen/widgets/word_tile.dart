import 'package:flutter/material.dart';
import 'package:lune/core/text_script.dart';
import 'package:lune/services/thin_models/saved_word_thin_model.dart';
import 'package:lune/ui/shared/theme/app_colors.dart';
import 'package:lune/ui/shared/theme/app_motion.dart';
import 'package:lune/ui/shared/theme/app_typography.dart';

/// One saved word on the wall. It shrinks away before it is forgotten.
class WordTile extends StatefulWidget {
  const WordTile({super.key, required this.word, required this.onRemoved});

  final SavedWordThinModel word;
  final VoidCallback onRemoved;

  @override
  State<WordTile> createState() => _WordTileState();
}

class _WordTileState extends State<WordTile> {
  bool _isLeaving = false;

  void _leave() {
    if (MediaQuery.disableAnimationsOf(context)) return widget.onRemoved();
    setState(() => _isLeaving = true);
  }

  @override
  Widget build(BuildContext context) {
    final word = widget.word;
    final source = [
      if (word.line.isNotEmpty) '“${word.line}”',
      if (word.song.isNotEmpty) word.song,
    ].join(' · ');
    return TweenAnimationBuilder<double>(
      tween: Tween(end: _isLeaving ? 0 : 1),
      duration: AppMotion.slow,
      curve: AppMotion.settle,
      onEnd: () {
        if (_isLeaving) widget.onRemoved();
      },
      builder: (context, presence, child) => Opacity(
        opacity: presence.clamp(0.0, 1.0),
        child: Transform.scale(scale: .8 + .2 * presence, child: child),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.glass,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      word.word,
                      textDirection: isRightToLeftText(word.word)
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      style: display(21, text: word.word),
                    ),
                  ),
                  IconButton(
                    onPressed: _leave,
                    tooltip: 'Remove ${word.word}',
                    icon: const Icon(Icons.close_rounded, size: 16),
                    color: AppColors.textQuiet,
                  ),
                ],
              ),
              Text(
                word.meaning,
                style: const TextStyle(color: AppColors.textSoft),
              ),
              if (source.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    source,
                    textDirection: isRightToLeftText(word.line)
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textQuiet,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
