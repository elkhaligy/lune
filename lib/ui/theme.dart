import 'package:flutter/material.dart';

abstract final class AppColors {
  static const ink = Color(0xFF1A1030);
  static const night = Color(0xFF0B0716);
  // See-through white, so it takes the hue of whatever cover is behind it.
  static const translation = Color(0xC7FFFFFF);
}

abstract final class AppMotion {
  static const fast = Duration(milliseconds: 150);
  static const slow = Duration(milliseconds: 300);
  static const line = Duration(milliseconds: 500);
  static const cover = Duration(milliseconds: 700);
  static const turn = Duration(seconds: 70);

  /// One turn of a record, at 33 a minute.
  static const spin = Duration(milliseconds: 1800);
  static const settle = Cubic(.2, .9, .2, 1);

  // Critically damped: they start fast and settle without bouncing.
  /// Following the song, slow enough to read along.
  static final follow = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 55,
  );

  /// Answering the mouse wheel.
  static final wheel = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 220,
  );
}

/// The heavy face of the lyrics and titles.
TextStyle display(double size) => TextStyle(
  fontFamily: 'Jakarta',
  fontSize: size,
  height: 1.2,
  fontWeight: FontWeight.w800,
  fontVariations: const [FontVariation('wght', 800)],
  letterSpacing: -size * .022,
  color: Colors.white,
);

final appTheme = ThemeData(
  brightness: Brightness.dark,
  fontFamily: 'Jakarta',
  scaffoldBackgroundColor: AppColors.night,
  splashFactory: NoSplash.splashFactory,
);
