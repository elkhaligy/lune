import 'package:flutter/material.dart';

abstract final class AppMotion {
  static const fast = Duration(milliseconds: 150);
  static const slow = Duration(milliseconds: 300);
  static const line = Duration(milliseconds: 500);
  static const cover = Duration(milliseconds: 700);
  static const turn = Duration(seconds: 70);

  /// One turn of a record, at 33 a minute.
  static const spin = Duration(milliseconds: 1800);

  /// How often the progress line is brought up to date and looping checked.
  /// The words and the current line follow every frame.
  static const positionInterval = Duration(milliseconds: 100);

  /// How long the volume stays on screen after the last change.
  static const volumeShown = Duration(milliseconds: 1100);
  static const loading = Duration(milliseconds: 900); // one wave
  static const moonTurn = Duration(milliseconds: 1400);

  /// The shadow crossing the play button when a song is skipped.
  static const sweep = Duration(milliseconds: 700);
  static const moonGlow = Duration(seconds: 3); // one way, in or out
  /// For what replaces something else: it waits for the old to leave.
  static const afterLeaving = Interval(.45, 1);
  static const settle = Cubic(.2, .9, .2, 1);
  static const easeOut = Curves.easeOut;
  static const breath = Curves.easeInOut;

  // Critically damped: they start fast and settle without bouncing.
  /// Text lands on whole pixels, so a scroll creeping slower than this, a
  /// pixel a frame, ends in separate hops.
  static const slowestScrollPerSecond = 60.0;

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
