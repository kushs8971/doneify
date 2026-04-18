import 'package:doneify_reimagined/core/models/todo_counts_model.dart';
import 'package:doneify_reimagined/core/models/user_model.dart';
import 'package:flutter/cupertino.dart';

class UserModelProvider extends ChangeNotifier {
  UserModel? _userModel;

  UserModel? get userModel => _userModel;

  void setUserModel(UserModel userModel) {
    _userModel = userModel;
    notifyListeners();
  }

  void updateTodoCounts(TodoCounts counts) {
    _userModel?.todoCounts = counts;
    notifyListeners();
  }

  void clear() {
    _userModel = null;
    notifyListeners();
  }
}
