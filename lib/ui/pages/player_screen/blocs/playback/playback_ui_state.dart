import 'package:equatable/equatable.dart';

class PlaybackUiState extends Equatable {
  const PlaybackUiState({
    this.isPlaying = false,
    this.positionSeconds = 0,
    this.volume = 0,
  });

  final bool isPlaying;
  final double positionSeconds;
  final double volume;

  PlaybackUiState copyWith({
    bool? isPlaying,
    double? positionSeconds,
    double? volume,
  }) => PlaybackUiState(
    isPlaying: isPlaying ?? this.isPlaying,
    positionSeconds: positionSeconds ?? this.positionSeconds,
    volume: volume ?? this.volume,
  );

  @override
  List<Object?> get props => [isPlaying, positionSeconds, volume];
}
