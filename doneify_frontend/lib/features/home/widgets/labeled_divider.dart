import 'package:doneify_reimagined/core/theme/app_font_styles.dart';
import 'package:flutter/material.dart';

class LabeledDivider extends StatelessWidget {
  final String title;
  final Color dividerColor;
  final double dividerThickness;
  final double spacing;

  const LabeledDivider({
    super.key,
    required this.title,
    this.dividerColor = Colors.black,
    this.dividerThickness = 1,
    this.spacing = 10
  });

  @override
  Widget build(BuildContext context) {
    final double height = MediaQuery.of(context).size.height;

    return Row(
      children: [
        Expanded(
          child: Divider(color: dividerColor, thickness: dividerThickness),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: spacing),
          child: Text(
            title,
            style: AppFontStyles.priorityDropDownStyle(context, height),
          ),
        ),
        Expanded(
          child: Divider(color: dividerColor, thickness: dividerThickness),
        ),
      ],
    );
  }
}
