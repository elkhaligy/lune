import 'package:equatable/equatable.dart';

class TrackThinModel extends Equatable {
  const TrackThinModel({
    required this.id,
    required this.title,
    required this.artist,
    this.album = '',
    this.durationSeconds = 0,
    this.isAdvertisement = false,
    this.coverUrl = '',
  });

  final String id;
  final String title;
  final String artist;
  final String album;
  final double durationSeconds;
  final bool isAdvertisement;
  final String coverUrl;

  @override
  List<Object?> get props => [
    id,
    title,
    artist,
    album,
    durationSeconds,
    isAdvertisement,
    coverUrl,
  ];
}
