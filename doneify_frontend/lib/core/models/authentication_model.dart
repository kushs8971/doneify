import 'package:doneify_reimagined/core/models/base_model.dart';
import 'package:doneify_reimagined/core/models/todo_counts_model.dart';

class AuthenticationModel extends BaseModel {
  Data? data;

  AuthenticationModel({super.status, super.code, super.message, this.data});

  AuthenticationModel.fromJson(Map<String, dynamic> json)
    : super.fromJson(json) {
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  @override
  Map<String, dynamic> toJson() {
    final dataMap = super.toJson();
    if (data != null) {
      dataMap['data'] = data!.toJson();
    }
    return dataMap;
  }
}

class Data {
  User? user;
  String? accessToken;
  String? refreshToken;
  TodoCounts? todoCounts;

  Data({this.user, this.accessToken, this.refreshToken, this.todoCounts});

  Data.fromJson(Map<String, dynamic> json) {
    user = json['user'] != null ? User.fromJson(json['user']) : null;
    accessToken = json['accessToken'];
    refreshToken = json['refreshToken'];
    todoCounts = json['todoCounts'] != null
        ? TodoCounts.fromJson(json['todoCounts'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    if (user != null) data['user'] = user!.toJson();
    data['accessToken'] = accessToken;
    data['refreshToken'] = refreshToken;
    if (todoCounts != null) data['todoCounts'] = todoCounts!.toJson();
    return data;
  }
}

class User {
  String? id;
  String? name;
  String? email;

  User({this.id, this.name, this.email});

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    email = json['email'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['email'] = email;
    return data;
  }
}
