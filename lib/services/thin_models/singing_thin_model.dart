import 'package:equatable/equatable.dart';

/// How far the singer is.
class SingingThinModel extends Equatable {
  const SingingThinModel({
    this.lineIndex,
    this.sungShare = 0,
    this.repeatFromSeconds,
  });

  final int? lineIndex; // null before the first line or without timing
  final double sungShare; // of the line's letters, from 0 to 1

  /// Set when a looped line has just ended and must be played again.
  final double? repeatFromSeconds;

  @override
  List<Object?> get props => [lineIndex, sungShare, repeatFromSeconds];
}
