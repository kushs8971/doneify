import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class FieldLabel extends StatefulWidget {
  final String title;
  final bool isRequired;

  const FieldLabel({super.key, required this.title, this.isRequired = true});

  @override
  State<FieldLabel> createState() => _FieldLabelState();
}

class _FieldLabelState extends State<FieldLabel> {
  @override
  Widget build(BuildContext context) {
    final double height = MediaQuery.of(context).size.height;

    return Row(
      children: [
        Text(
          widget.title,
          style: TextStyle(
            fontSize: height * 0.016,
            fontWeight: FontWeight.w400,
            color: AppColors.black,
          ),
        ),
        Visibility(
          visible: widget.isRequired,
          child: Text(
            '*',
            style: TextStyle(
              fontSize: height * 0.016,
              fontWeight: FontWeight.w600,
              color: AppColors.red,
            ),
          ),
        ),
      ],
    );
  }
}
