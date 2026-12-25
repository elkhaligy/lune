import 'package:flutter/material.dart';

import 'package:paroles/ui/shared/theme/app_typography.dart';

/// The logo and name.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 10,
      children: [
        Image.asset(
          // White only, so it sits on any cover's colours.
          'assets/mark.png',
          width: 30,
          height: 30,
          opacity: const AlwaysStoppedAnimation(.92),
          filterQuality: FilterQuality.medium,
        ),
        Text('paroles', style: display(17)),
      ],
    );
  }
}
