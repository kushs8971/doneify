import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:doneify_reimagined/core/helper_functions.dart/dio_client.dart';
import 'package:doneify_reimagined/core/models/base_model.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class DeleteTaskRepository {
  static Dio get dio => DioClient.instance;

  static Future<BaseModel> deleteTask(String id) async {
    try {
      final baseUrl = dotenv.env['BASE_URL'];
      final todoUrl = dotenv.env['TASKS'];
      final fullUrl = '$baseUrl$todoUrl/$id';

      final response = await dio.delete(fullUrl);

      log('Raw Response - ${response.data}');

      if (response.statusCode == 204) {
        return BaseModel(code: 204, message: 'Successfully Deleted');
      } else {
        return BaseModel(
          code: response.statusCode,
          message: response.data['message'],
        );
      }
    } catch (error) {
      return BaseModel(code: 500, message: error.toString());
    }
  }
}
