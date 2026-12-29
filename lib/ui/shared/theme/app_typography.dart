import 'package:flutter/material.dart';
import 'package:lune/core/text_script.dart';
import 'package:lune/ui/shared/theme/app_colors.dart';

const _fallbackFonts = ['IBM Plex Sans Arabic'];

/// The heavy face of the lyrics and titles.
///
/// Pass [text] when it may contain Arabic: negative letter spacing breaks
/// Arabic cursive joining, and Arabic glyphs need extra line height.
TextStyle display(double size, {String? text}) {
  final isArabic = text != null && containsArabic(text);
  return TextStyle(
    fontFamily: 'Jakarta',
    fontFamilyFallback: _fallbackFonts,
    fontSize: size,
    height: isArabic ? 1.4 : 1.2,
    fontWeight: FontWeight.w800,
    fontVariations: const [FontVariation('wght', 800)],
    letterSpacing: isArabic ? 0 : -size * .022,
    color: AppColors.text,
  );
}
