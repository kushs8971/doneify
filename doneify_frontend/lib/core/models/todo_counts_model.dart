class TodoCounts {
  int? high;
  int? medium;
  int? low;
  int? none;

  TodoCounts({this.high, this.medium, this.low, this.none});

  TodoCounts.fromJson(Map<String, dynamic> json) {
    high = json['High'] ?? 0;
    medium = json['Medium'] ?? 0;
    low = json['Low'] ?? 0;
    none = json['None'] ?? 0;
  }

  Map<String, dynamic> toJson() {
    return {
      'High': high ?? 0,
      'Medium': medium ?? 0,
      'Low': low ?? 0,
      'None': none ?? 0,
    };
  }
}
