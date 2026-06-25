import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:home_finance_manager/core/network/api_endpoints.dart';
import 'package:home_finance_manager/core/network/sync_interceptor.dart';
import 'package:home_finance_manager/core/storage/secure_storage.dart';

class ApiClient {
  ApiClient._privateConstructor() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(SyncInterceptor());
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await SecureStorage.instance.getAccessToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) async {
          // If Unauthorized (401), try refreshing the access token
          if (error.response?.statusCode == 401) {
            final refreshed = await _refreshToken();
            if (refreshed) {
              // Retry the original request with new headers
              final options = error.requestOptions;
              final token = await SecureStorage.instance.getAccessToken();
              options.headers['Authorization'] = 'Bearer $token';
              
              try {
                final response = await _dio.fetch(options);
                return handler.resolve(response);
              } on DioException catch (e) {
                return handler.next(e);
              }
            }
          }
          return handler.next(error);
        },
      ),
    );
  }

  static final ApiClient instance = ApiClient._privateConstructor();

  late final Dio _dio;

  Dio get dio => _dio;

  Future<bool> _refreshToken() async {
    final refreshToken = await SecureStorage.instance.getRefreshToken();
    if (refreshToken == null) return false;

    try {
      final response = await Dio().post(
        '${ApiEndpoints.baseUrl}${ApiEndpoints.refresh}',
        data: {'refresh_token': refreshToken},
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final newAccessToken = response.data['data']['access_token'];
        await SecureStorage.instance.saveAccessToken(newAccessToken);
        return true;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Token refresh failed: $e');
      }
    }

    // Refresh token expired or invalid, clear all and log out
    await SecureStorage.instance.clearTokens();
    return false;
  }
}
