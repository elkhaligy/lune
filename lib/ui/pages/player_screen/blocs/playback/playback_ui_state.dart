import 'package:equatable/equatable.dart';

class PlaybackUiState extends Equatable {
  const PlaybackUiState({this.isPlaying = false, this.positionSeconds = 0});

  final bool isPlaying;
  final double positionSeconds;

  PlaybackUiState copyWith({bool? isPlaying, double? positionSeconds}) =>
      PlaybackUiState(
        isPlaying: isPlaying ?? this.isPlaying,
        positionSeconds: positionSeconds ?? this.positionSeconds,
      );

  @override
  List<Object?> get props => [isPlaying, positionSeconds];
}
