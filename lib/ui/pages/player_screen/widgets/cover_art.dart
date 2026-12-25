import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:paroles/ui/shared/theme/app_colors.dart';
import 'package:paroles/ui/shared/theme/app_motion.dart';

/// The album cover, which shrinks while paused and leans toward the pointer.
class CoverArt extends StatefulWidget {
  const CoverArt({super.key, required this.cover, required this.isPlaying});
  final Uint8List? cover;
  final bool isPlaying;

  @override
  State<CoverArt> createState() => _CoverArtState();
}

class _CoverArtState extends State<CoverArt> {
  Offset _lean = Offset.zero;

  @override
  Widget build(BuildContext context) {
    final cover = widget.cover;
    final isCalm = MediaQuery.disableAnimationsOf(context);
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, box) => MouseRegion(
          onHover: (event) {
            if (isCalm || !widget.isPlaying) return;
            setState(
              () => _lean = Offset(
                event.localPosition.dx / box.maxWidth - .5,
                event.localPosition.dy / box.maxHeight - .5,
              ),
            );
          },
          onExit: (_) => setState(() => _lean = Offset.zero),
          child: AnimatedScale(
            scale: widget.isPlaying ? 1 : .88,
            duration: isCalm ? Duration.zero : AppMotion.line,
            curve: AppMotion.settle,
            child: TweenAnimationBuilder<Offset>(
              tween: Tween(end: _lean),
              duration: AppMotion.slow,
              curve: AppMotion.easeOut,
              builder: (context, lean, child) => Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, .00125)
                  ..rotateX(lean.dy * .16)
                  ..rotateY(-lean.dx * .16),
                child: child,
              ),
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(14)),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 60,
                      spreadRadius: -12,
                      offset: Offset(0, 30),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: AnimatedSwitcher(
                    duration: AppMotion.cover,
                    child: cover == null
                        ? const ColoredBox(
                            color: AppColors.faint,
                            child: Center(
                              child: Icon(Icons.music_note_rounded, size: 56),
                            ),
                          )
                        : Image.memory(
                            cover,
                            key: ObjectKey(cover),
                            width: box.maxWidth,
                            height: box.maxHeight,
                            fit: BoxFit.cover,
                            gaplessPlayback: true,
                            semanticLabel: 'Album cover',
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
