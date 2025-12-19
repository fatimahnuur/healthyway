import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFFA8E10C);   // asosiy yashil
  static const bg = Color(0xFFE8F0E0);       // umumiy fon
  static const light = Color(0xFFF5F5F5);    // card/input background
  static const dark = Color(0xFF2E2E2E);     // matn rangi
}

ThemeData appTheme = ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: AppColors.bg,
  colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
  fontFamily: 'Roboto',
);
