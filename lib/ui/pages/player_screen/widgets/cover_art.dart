import 'dart:typed_data';
import 'dart:ui';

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
              // The whole sleeve moves, shadow and all.
              child: AnimatedSwitcher(
                duration: isCalm ? Duration.zero : AppMotion.cover,
                switchInCurve: AppMotion.settle,
                switchOutCurve: AppMotion.settle.flipped,
                transitionBuilder: (child, animation) => _DepthChange(
                  animation: animation,
                  isArriving: child.key == ObjectKey(cover),
                  child: child,
                ),
                child: _Sleeve(
                  key: ObjectKey(cover),
                  cover: cover,
                  size: box.maxWidth,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The new cover comes forward from in front, the old one steps back, both
/// softened while they pass.
class _DepthChange extends StatelessWidget {
  const _DepthChange({
    required this.animation,
    required this.isArriving,
    required this.child,
  });

  static const _arrivingFrom = 1.12;
  static const _leavingTo = .86;
  static const _blur = 8.0;

  final Animation<double> animation;
  final bool isArriving;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final presence = animation.value.clamp(0.0, 1.0);
        final away = isArriving ? _arrivingFrom : _leavingTo;
        final sigma = _blur * (1 - presence);
        return Opacity(
          opacity: presence,
          child: Transform.scale(
            scale: away + (1 - away) * presence,
            child: ImageFiltered(
              enabled: sigma > .05,
              imageFilter: ImageFilter.blur(
                sigmaX: sigma,
                sigmaY: sigma,
                tileMode: TileMode.decal,
              ),
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }
}

/// One cover with its rounded corners and shadow.
class _Sleeve extends StatelessWidget {
  const _Sleeve({super.key, required this.cover, required this.size});
  final Uint8List? cover;
  final double size;

  @override
  Widget build(BuildContext context) {
    final bytes = cover;
    return DecoratedBox(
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
        child: SizedBox.square(
          dimension: size,
          child: bytes == null
              ? const ColoredBox(
                  color: AppColors.faint,
                  child: Center(
                    child: Icon(Icons.music_note_rounded, size: 56),
                  ),
                )
              : Image.memory(
                  bytes,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  semanticLabel: 'Album cover',
                ),
        ),
      ),
    );
  }
}
