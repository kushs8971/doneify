import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:doneify_reimagined/core/helper_functions.dart/dio_client.dart';
import 'package:doneify_reimagined/core/models/authentication_body.dart';
import 'package:doneify_reimagined/core/models/authentication_model.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class LoginRepository {
  static Dio get dio => DioClient.instance;

  static Future<AuthenticationModel> login({
    required AuthenticationBody body,
  }) async {
    try {
      final baseUrl = dotenv.env['BASE_URL'];
      final loginUrl = dotenv.env['LOGIN'];
      final fullUrl = '$baseUrl$loginUrl';

      final response = await dio.post(fullUrl, data: body.toJson());
      log('Response Data: ${response.data}');
      log('Response Type: ${response.data.runtimeType}');

      if (response.statusCode == 200) {
        return AuthenticationModel.fromJson(response.data);
      } else {
        return AuthenticationModel(
          code: response.statusCode,
          message: response.data['message'],
        );
      }
    } catch (error, stacktrace) {
      log('Error - $error - $stacktrace');
      return AuthenticationModel(code: 500, message: error.toString());
    }
  }
}
