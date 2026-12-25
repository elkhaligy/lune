import 'dart:typed_data';

import 'package:equatable/equatable.dart';

import '../../domain/track.dart';

class PlaybackState extends Equatable {
  const PlaybackState({
    this.track,
    this.isPlaying = false,
    this.positionSeconds = 0,
    this.cover,
  });

  final Track? track;
  final bool isPlaying;
  final double positionSeconds;
  final Uint8List? cover;

  @override
  List<Object?> get props => [track, isPlaying, positionSeconds, cover];
}
