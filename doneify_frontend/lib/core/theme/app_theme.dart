import 'package:flutter/material.dart';
import 'package:gradient_borders/gradient_borders.dart';

import 'app_colors.dart';

ThemeData theme(BuildContext context) {
  return ThemeData(
    fontFamily: 'Argentum',
    bottomSheetTheme: const BottomSheetThemeData(backgroundColor: Colors.white),
    scaffoldBackgroundColor: Colors.white,
    inputDecorationTheme: InputDecorationTheme(
      contentPadding: const EdgeInsets.all(13),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      focusedBorder: GradientOutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primary],
        ),
      ),
      hintStyle: TextStyle(
        fontSize: MediaQuery.of(context).size.height * 0.016,
        fontWeight: FontWeight.w500,
        color: const Color(0xFFBDBDBD),
      ),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: AppColors.primary,
      selectionColor: AppColors.primary.withAlpha(100),
      selectionHandleColor: AppColors.primary,
    ),
  );
}
