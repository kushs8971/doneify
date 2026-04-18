import 'package:doneify_reimagined/core/theme/app_colors.dart';
import 'package:doneify_reimagined/core/theme/app_font_styles.dart';
import 'package:flutter/material.dart';

class NoTasksWidget extends StatelessWidget {
  const NoTasksWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final double height = MediaQuery.of(context).size.height;
    return Column(
      mainAxisAlignment: .center,
      children: [
        Icon(
          Icons.inbox_rounded,
          size: height * 0.08,
          color: AppColors.lightGrey,
        ),
        const SizedBox(height: 10),
        Text(
          'No Tasks Found!',
          style: AppFontStyles.priorityDropDownStyle(context, height),
        ),
      ],
    );
  }
}
