import 'package:flutter/material.dart';

/// The window is painted from the cover, so everything on it is white or
/// see-through white, named here by the job it does.
abstract final class AppColors {
  static const ink = Color(0xFF1A1030); // symbols on a solid white button
  static const night = Color(0xFF0B0716); // behind and over the cover

  static const text = Colors.white;
  static const textSoft = Colors.white70;
  static const textQuiet = Colors.white60;
  // See-through, so it takes the hue of whatever cover is behind it.
  static const translation = Color(0xC7FFFFFF);
  static const unsung = Color(0x6BFFFFFF);

  static const solid = Colors.white; // the one button that stands out
  static const umbra = Color(0xFF2A1C46); // the shadow crossing its moon
  static const glass = Color(0x14FFFFFF); // the capsule holding controls
  static const glassHovered = Color(0x24FFFFFF);
  static const faint = Colors.white10;
  static const track = Colors.white24;
  static const selected = Colors.white24;
  static const gleam = Colors.white54; // light caught on a record

  static const label = Color(0x99000000); // behind words on the cover
  static const card = Color(0xF21A1028); // a note floating over the lyrics
  static const shadow = Color(0x80000000);
  // Darkest at the sides, where the cover and the window's edge are.
  static const scrim = [
    Color(0xA80B0716),
    Color(0x520B0716),
    Color(0x940B0716),
  ];

  // Masks: only the alpha counts.
  static const maskShown = Colors.white;
  static const maskEdge = Color(0xB0FFFFFF);
  static const maskGlow = [
    Color(0xE6FFFFFF),
    Color(0x99FFFFFF),
    Color(0x00FFFFFF),
  ];
  static const maskHidden = Color(0x00FFFFFF);
}
