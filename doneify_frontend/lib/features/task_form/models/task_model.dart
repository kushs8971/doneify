import 'package:doneify_reimagined/core/models/base_model.dart';

class TaskModel extends BaseModel {
  Data? data;

  TaskModel({super.status, super.code, super.message, this.data});

  TaskModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    code = json['code'];
    message = json['message'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['code'] = code;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  int? count;
  List<Todos>? todos;

  Data({this.count, this.todos});

  Data.fromJson(Map<String, dynamic> json) {
    count = json['count'];
    if (json['todos'] != null) {
      todos = <Todos>[];
      json['todos'].forEach((v) {
        todos!.add(Todos.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['count'] = count;
    if (todos != null) {
      data['todos'] = todos!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Todos {
  String? sId;
  String? name;
  String? description;
  String? priority;
  String? dueDate;
  String? userId;
  String? createdAt;
  String? updatedAt;
  int? iV;

  Todos({
    this.sId,
    this.name,
    this.description,
    this.priority,
    this.dueDate,
    this.userId,
    this.createdAt,
    this.updatedAt,
    this.iV,
  });

  Todos.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    name = json['name'];
    description = json['description'];
    priority = json['priority'];
    dueDate = json['dueDate'];
    userId = json['userId'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['name'] = name;
    data['description'] = description;
    data['priority'] = priority;
    data['dueDate'] = dueDate;
    data['userId'] = userId;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['__v'] = iV;
    return data;
  }
}
