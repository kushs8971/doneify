import 'package:intl/intl.dart';

class GetTasksQuery {
  final String? priority;
  final String? search;
  final DateTime? startDate;
  final DateTime? endDate;
  final int page;
  final int limit;

  GetTasksQuery({
    this.priority,
    this.search,
    this.startDate,
    this.endDate,
    this.page = 1,
    this.limit = 10,
  });

  Map<String, dynamic> toJson() {
    final formatter = DateFormat('yyyy-MM-dd');

    return {
      if (priority != null && priority != 'All') 'priority': priority,
      if (search != null && search!.isNotEmpty) 'search': search,
      if (startDate != null) 'startDate': formatter.format(startDate!),
      if (endDate != null) 'endDate': formatter.format(endDate!),
      'page': page,
      'limit': limit,
    };
  }
}
