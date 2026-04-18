import 'package:doneify_reimagined/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class CustomGlobalLoader extends StatelessWidget {
  const CustomGlobalLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return CircularProgressIndicator(color: AppColors.primary);
  }
}