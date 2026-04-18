import 'package:dio/dio.dart';
import 'package:doneify_reimagined/core/helper_functions.dart/dio_client.dart';
import 'package:doneify_reimagined/core/models/authentication_body.dart';
import 'package:doneify_reimagined/core/models/authentication_model.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class SignupRepository {
  static Dio get dio => DioClient.instance;

  static Future<AuthenticationModel> signup({
    required AuthenticationBody body,
  }) async {
    try {
      final baseUrl = dotenv.env['BASE_URL'];
      final loginUrl = dotenv.env['SIGNUP'];
      final fullUrl = '$baseUrl$loginUrl';

      final response = await dio.post(fullUrl, data: body.toJson());

      if (response.statusCode == 201) {
        return AuthenticationModel.fromJson(response.data);
      } else {
        return AuthenticationModel(
          code: response.statusCode,
          message: response.data['message'],
        );
      }
    } catch (error) {
      return AuthenticationModel(code: 500, message: error.toString());
    }
  }
}
