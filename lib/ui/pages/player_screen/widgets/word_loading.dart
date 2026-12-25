import 'dart:math';

import 'package:flutter/material.dart';
import 'package:paroles/ui/shared/theme/app_colors.dart';
import 'package:paroles/ui/shared/theme/app_motion.dart';

const _bars = 5;
const _barWidth = 4.0;
const _lowest = 6.0;
const _highest = 24.0;
// How far behind its neighbour each bar is, in turns.
const _lag = .14;

/// Bars rising in turn, like a small equaliser, while a word is looked up.
class WordLoading extends StatefulWidget {
  const WordLoading({super.key});

  @override
  State<WordLoading> createState() => _WordLoadingState();
}

class _WordLoadingState extends State<WordLoading>
    with SingleTickerProviderStateMixin {
  late final _wave = AnimationController(
    vsync: this,
    duration: AppMotion.loading,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context) ? _wave.stop() : _wave.repeat();
  }

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Looking it up',
      child: SizedBox(
        height: _highest + 8,
        child: AnimatedBuilder(
          animation: _wave,
          builder: (context, _) => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: _barWidth,
            children: [for (var index = 0; index < _bars; index++) _bar(index)],
          ),
        ),
      ),
    );
  }

  Widget _bar(int index) {
    final rise = (1 + sin((_wave.value - index * _lag) * 2 * pi)) / 2;
    return Container(
      width: _barWidth,
      height: _lowest + (_highest - _lowest) * rise,
      decoration: BoxDecoration(
        color: Color.lerp(AppColors.track, AppColors.solid, rise),
        borderRadius: BorderRadius.circular(_barWidth / 2),
      ),
    );
  }
}
