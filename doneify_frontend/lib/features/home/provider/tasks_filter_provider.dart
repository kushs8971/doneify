import 'package:flutter/cupertino.dart';

class TasksFilterProvider extends ChangeNotifier {
  String _selectedPriority = 'All';
  String _searchQuery = '';
  DateTime? _startDate;
  DateTime? _endDate;
  String get selectedPriority => _selectedPriority;
  String get searchQuery => _searchQuery;
  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;
  void setPriority(String priority) {
    if (_selectedPriority == priority) return;
    _selectedPriority = priority;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setDateRange(DateTime? start, DateTime? end) {
    _startDate = start;
    _endDate = end;
    notifyListeners();
  }

  void clearDateRange() {
    _startDate = null;
    _endDate = null;
    notifyListeners();
  }

  void clearFilters() {
    _selectedPriority = 'All';
    _searchQuery = '';
    _startDate = null;
    _endDate = null;
    notifyListeners();
  }
}
