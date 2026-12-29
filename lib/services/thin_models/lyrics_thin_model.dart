import 'package:equatable/equatable.dart';
import 'package:lune/services/thin_models/lyric_line_thin_model.dart';

class LyricsThinModel extends Equatable {
  const LyricsThinModel(
    this.lines, {
    this.isTimed = false,
    this.isTranslated = false,
    this.language = '',
  });

  final List<LyricLineThinModel> lines;
  final bool isTimed;
  final bool isTranslated;
  final String language; // detected language code, such as "fr", "ru", "ar"

  @override
  List<Object?> get props => [lines, isTimed, isTranslated, language];
}
