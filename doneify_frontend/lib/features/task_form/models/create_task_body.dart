class CreateTaskBody {
  final String name;
  final String description;
  final String priority;
  final DateTime dueDate;

  CreateTaskBody({
    required this.name,
    required this.description,
    required this.priority,
    required this.dueDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'priority': priority,
      'dueDate': dueDate.toIso8601String(),
    };
  }
}
