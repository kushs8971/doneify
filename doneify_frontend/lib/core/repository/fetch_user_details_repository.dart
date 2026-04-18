import 'package:dio/dio.dart';
import 'package:doneify_reimagined/core/helper_functions.dart/dio_client.dart';
import 'package:doneify_reimagined/core/models/user_details_model.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class FetchUserDetailsRepository {
  static Dio get dio => DioClient.instance;

  static Future<UserDetailsModel> fetchUserDetails() async {
    try {
      final baseUrl = dotenv.env['BASE_URL'];
      final loginUrl = dotenv.env['USER'];
      final fullUrl = '$baseUrl$loginUrl';

      final response = await dio.get(
        fullUrl,
      );

      if (response.statusCode == 200) {
        return UserDetailsModel.fromJson(response.data);
      } else {
        return UserDetailsModel(message: response.data['message']);
      }
    } catch (error) {
      return UserDetailsModel(message: error.toString());
    }
  }
}
