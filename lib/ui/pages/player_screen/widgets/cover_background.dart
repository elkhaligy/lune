import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:paroles/ui/shared/theme/app_colors.dart';
import 'package:paroles/ui/shared/theme/app_motion.dart';

/// The cover itself, melted into slowly turning fields of colour.
class CoverBackground extends StatefulWidget {
  const CoverBackground({super.key, required this.cover});
  final Uint8List? cover;

  @override
  State<CoverBackground> createState() => _CoverBackgroundState();
}

class _CoverBackgroundState extends State<CoverBackground>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(vsync: this, duration: AppMotion.turn);
  ui.Image? _melted;

  @override
  void initState() {
    super.initState();
    _melt();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context) ? _turn.stop() : _turn.repeat();
  }

  @override
  void didUpdateWidget(CoverBackground old) {
    super.didUpdateWidget(old);
    if (old.cover != widget.cover) _melt();
  }

  /// Blurred once per song, so turning it costs next to nothing.
  Future<void> _melt() async {
    final cover = widget.cover;
    ui.Image? melted;
    if (cover != null) {
      try {
        melted = await meltCover(cover);
      } on Exception {
        melted = null; // not a readable image
      }
    }
    if (!mounted || cover != widget.cover) return melted?.dispose();
    setState(() => _melted = melted);
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.night),
        AnimatedSwitcher(
          duration: AppMotion.cover,
          child: _melted == null
              ? const SizedBox.expand()
              : LayoutBuilder(
                  key: ObjectKey(_melted),
                  builder: (context, box) {
                    // A square this wide covers the window at every angle.
                    final side = box.biggest.longestSide * 1.5;
                    return ClipRect(
                      child: OverflowBox(
                        maxWidth: side,
                        maxHeight: side,
                        child: RotationTransition(
                          turns: _turn,
                          child: RawImage(
                            image: _melted,
                            width: side,
                            height: side,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: AppColors.scrim,
            ),
          ),
        ),
      ],
    );
  }
}

Future<ui.Image> meltCover(Uint8List bytes) async {
  const size = 256.0;
  final codec = await ui.instantiateImageCodec(bytes, targetWidth: 64);
  final cover = (await codec.getNextFrame()).image;
  final recorder = ui.PictureRecorder();
  const saturation = 1.9, brightness = .78;
  const red = .2126, green = .7152, blue = .0722;
  const keep = saturation, mix = 1 - saturation;
  Canvas(recorder).drawImageRect(
    cover,
    Rect.fromLTWH(0, 0, cover.width.toDouble(), cover.height.toDouble()),
    const Rect.fromLTWH(0, 0, size, size),
    Paint()
      ..filterQuality = FilterQuality.medium
      ..imageFilter = ui.ImageFilter.blur(
        sigmaX: 24,
        sigmaY: 24,
        tileMode: TileMode.mirror,
      )
      ..colorFilter = const ColorFilter.matrix([
        (mix * red + keep) * brightness,
        mix * green * brightness,
        mix * blue * brightness,
        0,
        0, //
        mix * red * brightness,
        (mix * green + keep) * brightness,
        mix * blue * brightness,
        0,
        0, //
        mix * red * brightness,
        mix * green * brightness,
        (mix * blue + keep) * brightness,
        0,
        0, //
        0, 0, 0, 1, 0,
      ]),
  );
  final picture = recorder.endRecording();
  final melted = await picture.toImage(size.toInt(), size.toInt());
  picture.dispose();
  cover.dispose();
  return melted;
}
