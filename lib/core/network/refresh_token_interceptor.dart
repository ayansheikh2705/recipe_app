import 'package:dio/dio.dart';
import 'package:recipe_app/core/storage/secure_storage_service.dart';

class RefreshTokenInterceptor extends Interceptor {
  final SecureStorageService _secureStorage;
  final Future<void> Function() _onRefreshFailed;

  RefreshTokenInterceptor(this._secureStorage, this._onRefreshFailed);

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // If we get a 401 Unauthorized, we attempt to refresh the token.
    // Avoid intercepting the auth endpoints (login, refresh) to prevent infinite loops.
    final requestPath = err.requestOptions.path;
    if (err.response?.statusCode == 401 &&
        !requestPath.contains('auth/login') &&
        !requestPath.contains('auth/refresh')) {
      
      final refreshToken = await _secureStorage.getRefreshToken();
      if (refreshToken != null && refreshToken.isNotEmpty) {
        try {
          final dio = Dio();
          final response = await dio.post(
            'https://dummyjson.com/auth/refresh',
            data: {
              'refreshToken': refreshToken,
            },
          );

          if (response.statusCode == 200 && response.data != null) {
            final newAccessToken = response.data['accessToken'] as String;
            final newRefreshToken = response.data['refreshToken'] as String;

            // Save new tokens securely
            await _secureStorage.saveAccessToken(newAccessToken);
            await _secureStorage.saveRefreshToken(newRefreshToken);

            // Retry the original request with the new access token
            final requestOptions = err.requestOptions;
            requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';

            final retryDio = Dio();
            final retryResponse = await retryDio.request(
              requestOptions.uri.toString(),
              data: requestOptions.data,
              queryParameters: requestOptions.queryParameters,
              options: Options(
                method: requestOptions.method,
                headers: requestOptions.headers,
              ),
            );

            return handler.resolve(retryResponse);
          }
        } catch (e) {
          // If refresh token request fails (e.g. refresh token is also expired)
          await _onRefreshFailed();
        }
      } else {
        // No refresh token available, logout
        await _onRefreshFailed();
      }
    }
    
    super.onError(err, handler);
  }
}
