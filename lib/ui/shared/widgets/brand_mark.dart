import 'package:flutter/material.dart';
import 'package:lune/ui/shared/widgets/eclipse_mark.dart';

import 'package:lune/ui/shared/theme/app_typography.dart';

/// The logo and name.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.songId});
  final String? songId;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 10,
      children: [
        EclipseMark(songId: songId),
        Text('lune', style: display(17)),
      ],
    );
  }
}
