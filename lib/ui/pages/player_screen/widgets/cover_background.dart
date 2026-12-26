import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:lune/ui/shared/theme/app_colors.dart';
import 'package:lune/ui/shared/theme/app_motion.dart';
import 'package:lune/ui/pages/player_screen/widgets/cover_palette.dart';
import 'package:lune/ui/pages/player_screen/widgets/grain.dart';
import 'package:lune/ui/pages/player_screen/widgets/liquid_painter.dart';

/// The cover's colours, adrift like liquid.
class CoverBackground extends StatefulWidget {
  const CoverBackground({super.key, required this.cover});
  final Uint8List? cover;

  @override
  State<CoverBackground> createState() => _CoverBackgroundState();
}

class _CoverBackgroundState extends State<CoverBackground>
    with SingleTickerProviderStateMixin {
  late final _drift = AnimationController(
    vsync: this,
    duration: AppMotion.drift,
  );
  List<Color>? _colors;
  ui.Image? _grain;

  @override
  void initState() {
    super.initState();
    _pickColors();
    makeGrain().then((grain) {
      if (!mounted) return grain.dispose();
      setState(() => _grain = grain);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context) ? _drift.stop() : _drift.repeat();
  }

  @override
  void didUpdateWidget(CoverBackground old) {
    super.didUpdateWidget(old);
    if (old.cover != widget.cover) _pickColors();
  }

  Future<void> _pickColors() async {
    final cover = widget.cover;
    List<Color>? colors;
    if (cover != null) {
      try {
        colors = await coverPalette(cover);
      } on Exception {
        colors = null; // not a readable image
      }
    }
    if (!mounted || cover != widget.cover) return;
    setState(() => _colors = colors);
  }

  @override
  void dispose() {
    _drift.dispose();
    _grain?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = _colors;
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.night),
        AnimatedSwitcher(
          duration: AppMotion.cover,
          child: colors == null
              ? const SizedBox.expand()
              // Painted apart, so the drifting repaints nothing else.
              : RepaintBoundary(
                  key: ObjectKey(colors),
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: LiquidPainter(
                      colors: colors,
                      drift: _drift,
                      grain: _grain,
                    ),
                  ),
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
