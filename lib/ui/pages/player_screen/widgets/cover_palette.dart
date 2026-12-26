/// Picks the colours the background is made of from a cover.
library;

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

const coverColorCount = 4;
const _sampledWidth = 24;
// Lifted so that a dull cover still colours the window, held down so that white
// text stays readable over a pale one.
const _saturationGain = 1.35;
const _lightest = .55;
const _darkest = .22;

/// Throws for bytes that are not an image.
Future<List<Color>> coverPalette(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(
    bytes,
    targetWidth: _sampledWidth,
  );
  final image = (await codec.getNextFrame()).image;
  final data = await image.toByteData();
  image.dispose();
  codec.dispose();
  return paletteOf([
    for (var at = 0; at < data!.lengthInBytes; at += 4)
      Color.fromARGB(
        255,
        data.getUint8(at),
        data.getUint8(at + 1),
        data.getUint8(at + 2),
      ),
  ]);
}

/// The most common colour, then those that are both common and unlike the ones
/// already taken.
List<Color> paletteOf(List<Color> pixels) {
  // Near shades are counted together.
  final groups = <int, List<Color>>{};
  for (final pixel in pixels) {
    final key =
        ((pixel.r * 5).round() * 36) +
        ((pixel.g * 5).round() * 6) +
        (pixel.b * 5).round();
    (groups[key] ??= []).add(pixel);
  }
  final shades = [
    for (final group in groups.values) (_average(group), group.length),
  ]..sort((a, b) => b.$2.compareTo(a.$2));

  final picked = [shades.first.$1];
  while (picked.length < coverColorCount && picked.length < shades.length) {
    double worth((Color, int) shade) =>
        picked.map((other) => _distance(shade.$1, other)).reduce(_smaller) *
        (1 + shade.$2 / pixels.length * 4);
    picked.add(
      shades.reduce((best, next) => worth(next) > worth(best) ? next : best).$1,
    );
  }
  return [
    for (var index = 0; index < coverColorCount; index++)
      _fit(picked[index % picked.length]),
  ];
}

double _smaller(double a, double b) => a < b ? a : b;

double _distance(Color a, Color b) =>
    (a.r - b.r) * (a.r - b.r) +
    (a.g - b.g) * (a.g - b.g) +
    (a.b - b.b) * (a.b - b.b);

Color _average(List<Color> colors) {
  var red = 0.0, green = 0.0, blue = 0.0;
  for (final color in colors) {
    red += color.r;
    green += color.g;
    blue += color.b;
  }
  final count = colors.length;
  return Color.from(
    alpha: 1,
    red: red / count,
    green: green / count,
    blue: blue / count,
  );
}

Color _fit(Color color) {
  final hsl = HSLColor.fromColor(color);
  return hsl
      .withSaturation((hsl.saturation * _saturationGain).clamp(0.0, 1.0))
      .withLightness(hsl.lightness.clamp(_darkest, _lightest))
      .toColor();
}
