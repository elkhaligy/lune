import 'package:flutter/material.dart';
import 'package:paroles/ui/shared/theme/app_colors.dart';

/// The heavy face of the lyrics and titles.
TextStyle display(double size) => TextStyle(
  fontFamily: 'Jakarta',
  fontSize: size,
  height: 1.2,
  fontWeight: FontWeight.w800,
  fontVariations: const [FontVariation('wght', 800)],
  letterSpacing: -size * .022,
  color: AppColors.text,
);
