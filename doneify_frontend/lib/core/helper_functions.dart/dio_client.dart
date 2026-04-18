import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:doneify_reimagined/core/models/refresh_token_body.dart';
import 'package:doneify_reimagined/core/repository/refresh_token_repository.dart';
import 'package:doneify_reimagined/core/widgets/toast_helper.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DioClient {
  static final DioClient _instance = DioClient._internal();
  factory DioClient() => _instance;

  late final Dio dio;

  DioClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: dotenv.env['BASE_URL'] ?? '',
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        validateStatus: (status) {
          return status != null && status < 300;
        },
      ),
    );

    _addInterceptors();
  }

  void _addInterceptors() {
    bool isRefreshing = false;

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          const storage = FlutterSecureStorage();
          final token = await storage.read(key: 'token');

          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          return handler.next(options);
        },

        onError: (error, handler) async {
          if (error.type == DioExceptionType.connectionTimeout ||
              error.type == DioExceptionType.sendTimeout ||
              error.type == DioExceptionType.receiveTimeout) {
            _showGlobalToast('Request timed out. Please try again.');
          }
          if (error.response?.statusCode == 401) {
            log('🔴 401 detected → refreshing token');
            if (!isRefreshing) {
              isRefreshing = true;

              const storage = FlutterSecureStorage();
              final refreshToken = await storage.read(key: 'refresh_token');

              if (refreshToken == null) {
                return handler.next(error);
              }

              final response = await RefreshTokenRepository.refreshToken(
                RefreshTokenBody(refreshToken: refreshToken),
              );

              isRefreshing = false;

              if (response.code == 200 && response.data != null) {
                log('🟢 Token refreshed successfully');

                final newAccessToken = response.data!.accessToken;
                final newRefreshToken = response.data!.refreshToken;

                await storage.write(key: 'token', value: newAccessToken);
                await storage.write(
                  key: 'refresh_token',
                  value: newRefreshToken,
                );

                final requestOptions = error.requestOptions;

                requestOptions.headers['Authorization'] =
                    'Bearer $newAccessToken';

                final clonedRequest = await dio.fetch(requestOptions);

                return handler.resolve(clonedRequest);
              } else {
                await storage.deleteAll();
                _showGlobalToast('Session expired. Please login again.');
              }
            }
          }

          return handler.next(error);
        },
      ),
    );
  }

  void _showGlobalToast(String message) {
    ToastHelper.show(message);
  }

  static Dio get instance => _instance.dio;
}
