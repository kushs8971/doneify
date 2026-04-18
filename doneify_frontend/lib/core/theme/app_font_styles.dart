import 'package:doneify_reimagined/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class AppFontStyles {
  static TextStyle buttonStyle(BuildContext context, double height) {
    return TextStyle(
      fontSize: height * 0.018,
      fontWeight: FontWeight.w400,
      color: AppColors.white,
    );
  }

  static TextStyle appBarStyle(BuildContext context, double height) {
    return TextStyle(
      fontSize: height * 0.02,
      color: AppColors.white,
      fontWeight: FontWeight.w400,
    );
  }

  static TextStyle priorityDropDownStyle(BuildContext context, double height) {
    return TextStyle(
      fontSize: height * 0.016,
      color: AppColors.black,
      fontWeight: FontWeight.w400,
    );
  }
  
}