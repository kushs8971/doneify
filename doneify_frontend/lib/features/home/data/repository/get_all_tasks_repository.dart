import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:doneify_reimagined/core/helper_functions.dart/dio_client.dart';
import 'package:doneify_reimagined/features/home/data/models/get_all_tasks_model.dart';
import 'package:doneify_reimagined/features/home/data/models/get_tasks_query.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class GetAllTasksRepository {
  static Dio get dio => DioClient.instance;

  static Future<GetAllTasksModel> getAllTasks(GetTasksQuery query) async {
    try {
      final baseUrl = dotenv.env['BASE_URL'];
      final taskUrl = dotenv.env['TASKS'];
      final fullUrl = '$baseUrl$taskUrl';

      query.toJson().forEach((key, value) {
        log('Query Param -> $key: $value');
      });

      final response = await dio.get(
        fullUrl,
        queryParameters: query.toJson(),
      );

      if (response.statusCode == 200) {
        return GetAllTasksModel.fromJson(response.data);
      } else {
        return GetAllTasksModel(
          code: response.statusCode,
          message: response.data['message'],
        );
      }
    } catch (error, stacktrace) {
      log('Error - $error - $stacktrace');
      return GetAllTasksModel(message: error.toString());
    }
  }
}
