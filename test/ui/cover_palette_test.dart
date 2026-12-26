import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lune/ui/pages/player_screen/widgets/cover_palette.dart';

void main() {
  test('takes unlike colours, and keeps them readable under white text', () {
    final palette = paletteOf([
      for (var i = 0; i < 60; i++) const Color(0xFFF8F8F8),
      for (var i = 0; i < 20; i++) const Color(0xFFD02020),
      for (var i = 0; i < 10; i++) const Color(0xFF2040D0),
      for (var i = 0; i < 10; i++) const Color(0xFF101010),
    ]);
    expect(palette.toSet(), hasLength(coverColorCount));
    for (final color in palette) {
      expect(HSLColor.fromColor(color).lightness, inInclusiveRange(.21, .56));
    }
  });

  test('a cover of one colour still gives enough', () {
    expect(paletteOf([const Color(0xFF808080)]), hasLength(coverColorCount));
  });
}
