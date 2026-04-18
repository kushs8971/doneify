import 'package:flutter/material.dart';

enum Priority { high, medium, low, none }

extension PriorityExtension on Priority {
  String get label {
    switch (this) {
      case Priority.high:
        return 'High';
      case Priority.medium:
        return 'Medium';
      case Priority.low:
        return 'Low';
      case Priority.none:
        return 'None';
    }
  }

  Color get bgColor {
    switch (this) {
      case Priority.high:
        return const Color(0xFFFFF1F2);
      case Priority.medium:
        return const Color(0xFFFFF4E0);
      case Priority.low:
        return const Color(0xFFF0FDF4);
      case Priority.none:
        return const Color(0xFFE9EDEF);
    }
  }

  Color get textColor {
    switch (this) {
      case Priority.high:
        return const Color(0xFFDC2626);
      case Priority.medium:
        return const Color(0xFFF57C00);
      case Priority.low:
        return const Color(0xFF15803D);
      case Priority.none:
        return const Color(0xFF707B81);
    }
  }

  IconData get icon {
    switch (this) {
      case Priority.high:
        return Icons.priority_high;
      case Priority.medium:
        return Icons.remove;
      case Priority.low:
        return Icons.arrow_downward;
      case Priority.none:
        return Icons.do_not_disturb;
    }
  }
}
