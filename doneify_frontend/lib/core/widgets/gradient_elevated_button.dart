import 'dart:async';

import 'package:doneify_reimagined/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:gradient_elevated_button/gradient_elevated_button.dart';

import '../theme/app_font_styles.dart';
import '../theme/app_gradients.dart';

class CustomGradientButton extends StatelessWidget {
  final FutureOr<void> Function() onPressed;
  final String title;
  final bool isLoading;

  const CustomGradientButton({
    super.key,
    required this.onPressed,
    required this.title,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final double height = MediaQuery.of(context).size.height;

    return GradientElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: GradientElevatedButton.styleFrom(
        fixedSize: const Size(double.maxFinite, 50),
        backgroundGradient: AppGradients.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: isLoading
          ? Center(child: CircularProgressIndicator(color: AppColors.white))
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Center(
                child: Text(
                  title,
                  style: AppFontStyles.buttonStyle(context, height),
                ),
              ),
            ),
    );
  }
}
