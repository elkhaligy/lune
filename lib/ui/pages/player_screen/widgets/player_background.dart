import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paroles/ui/pages/player_screen/blocs/playback/playback_bloc.dart';
import 'package:paroles/ui/pages/player_screen/widgets/cover_background.dart';

/// Paints the window from the cover of the song that is on.
class PlayerBackground extends StatelessWidget {
  const PlayerBackground({super.key});

  @override
  Widget build(BuildContext context) => CoverBackground(
    cover: context.select((PlaybackBloc bloc) => bloc.state.screenData.cover),
  );
}
