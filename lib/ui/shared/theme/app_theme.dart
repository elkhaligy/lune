import 'package:flutter/material.dart';
import 'package:paroles/ui/shared/theme/app_colors.dart';

final appTheme = ThemeData(
  brightness: Brightness.dark,
  fontFamily: 'Jakarta',
  scaffoldBackgroundColor: AppColors.night,
  splashFactory: NoSplash.splashFactory,
);
