import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:paroles/services/thin_models/track_thin_model.dart';

class PlaybackScreenData extends Equatable {
  const PlaybackScreenData({this.track, this.coverUrl = '', this.cover});

  final TrackThinModel? track;
  final String coverUrl;
  final Uint8List? cover;

  PlaybackScreenData copyWith({
    ValueGetter<TrackThinModel?>? track,
    String? coverUrl,
    ValueGetter<Uint8List?>? cover,
  }) => PlaybackScreenData(
    track: track == null ? this.track : track(),
    coverUrl: coverUrl ?? this.coverUrl,
    cover: cover == null ? this.cover : cover(),
  );

  @override
  List<Object?> get props => [track, coverUrl, cover];
}
