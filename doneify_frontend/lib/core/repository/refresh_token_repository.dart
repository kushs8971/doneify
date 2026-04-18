import 'package:dio/dio.dart';
import 'package:doneify_reimagined/core/helper_functions.dart/dio_client.dart';
import 'package:doneify_reimagined/core/models/authentication_model.dart';
import 'package:doneify_reimagined/core/models/refresh_token_body.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class RefreshTokenRepository {
  static Dio get dio => DioClient.instance;

  static Future<AuthenticationModel> refreshToken(RefreshTokenBody body) async {
    try {
      final baseUrl = dotenv.env['BASE_URL'];
      final refreshUrl = dotenv.env['REFRESH_TOKEN'];
      final fullUrl = '$baseUrl$refreshUrl';
      final response = await dio.post(fullUrl, data: body.toJson());

      if (response.statusCode == 200) {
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
