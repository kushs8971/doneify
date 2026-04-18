import 'package:doneify_reimagined/core/models/base_model.dart';
import 'package:doneify_reimagined/core/models/todo_counts_model.dart';

class UserModel extends BaseModel {
  String? id;
  String? name;
  String? email;
  TodoCounts? todoCounts;

  UserModel({this.id, this.name, this.email, this.todoCounts, super.message});

  UserModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    email = json['email'];
    todoCounts = json['todoCounts'] != null
        ? TodoCounts.fromJson(json['todoCounts'])
        : TodoCounts();
  }

  @override
  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['email'] = email;
    data['todoCounts'] = todoCounts?.toJson() ?? TodoCounts().toJson();
    return data;
  }
}