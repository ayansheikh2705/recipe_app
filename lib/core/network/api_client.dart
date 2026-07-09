import 'package:dio/dio.dart';
import 'package:recipe_app/core/network/auth_interceptor.dart';
import 'package:recipe_app/core/network/logging_interceptor.dart';
import 'package:recipe_app/core/network/refresh_token_interceptor.dart';
import 'package:recipe_app/core/storage/secure_storage_service.dart';

class ApiClient {
  final Dio dio;

  ApiClient({
    required SecureStorageService secureStorage,
    required Future<void> Function() onRefreshFailed,
  }) : dio = Dio(
          BaseOptions(
            baseUrl: 'https://dummyjson.com',
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
          ),
        ) {
    dio.interceptors.addAll([
      AuthInterceptor(secureStorage),
      RefreshTokenInterceptor(secureStorage, onRefreshFailed),
      LoggingInterceptor(),
    ]);
  }
}
