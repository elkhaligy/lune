import 'package:equatable/equatable.dart';
import 'package:paroles/services/thin_models/lyric_line_thin_model.dart';

class LyricsThinModel extends Equatable {
  const LyricsThinModel(
    this.lines, {
    this.isTimed = false,
    this.isTranslated = false,
  });

  final List<LyricLineThinModel> lines;
  final bool isTimed;
  final bool isTranslated;

  @override
  List<Object?> get props => [lines, isTimed, isTranslated];
}
