import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

const _side = 128;
const _strength = 9; // of 255

/// A tile of faint specks.
Future<ui.Image> makeGrain() {
  final random = Random(7);
  final pixels = Uint8List(_side * _side * 4);
  for (var at = 0; at < pixels.length; at += 4) {
    // Colour channels are already scaled by the alpha, as the format asks.
    final value = random.nextInt(_strength + 1);
    pixels
      ..[at] = value
      ..[at + 1] = value
      ..[at + 2] = value
      ..[at + 3] = _strength;
  }
  final done = Completer<ui.Image>();
  ui.decodeImageFromPixels(
    pixels,
    _side,
    _side,
    ui.PixelFormat.rgba8888,
    done.complete,
  );
  return done.future;
}
