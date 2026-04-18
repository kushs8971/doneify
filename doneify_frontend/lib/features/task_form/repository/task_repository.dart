import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:doneify_reimagined/core/helper_functions.dart/dio_client.dart';
import 'package:doneify_reimagined/features/task_form/models/create_task_body.dart';
import 'package:doneify_reimagined/features/task_form/models/create_task_model.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class TaskRepository {
  static Dio get dio => DioClient.instance;

  static Future<CreateTaskModel> createOrEditTask({
    required CreateTaskBody body,
    String? taskId,
  }) async {
    try {
      final baseUrl = dotenv.env['BASE_URL'];
      final tasksEndpoint = dotenv.env['TASKS'];
      final url = taskId != null
          ? '$baseUrl$tasksEndpoint/$taskId'
          : '$baseUrl$tasksEndpoint';

      final response = await dio.request(
        url,
        data: body.toJson(),
        options: Options(method: taskId != null ? 'PUT' : 'POST'),
      );

      log('Response - ${response.statusCode} - ${response.data}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        return CreateTaskModel.fromJson(response.data);
      } else {
        return CreateTaskModel(
          code: response.statusCode,
          message: response.data['message'],
        );
      }
    } catch (error) {
      return CreateTaskModel(message: error.toString());
    }
  }
}
