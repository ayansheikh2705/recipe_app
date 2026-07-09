import 'package:dio/dio.dart';
import 'package:recipe_app/features/auth/data/models/auth_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthModel> login(String username, String password);
  Future<AuthModel> getMe(String accessToken, String refreshToken);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio _dio;

  AuthRemoteDataSourceImpl(this._dio);

  @override
  Future<AuthModel> login(String username, String password) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {
          'username': username,
          'password': password,
        },
      );
      if (response.statusCode == 200 && response.data != null) {
        return AuthModel.fromJson(response.data);
      } else {
        throw Exception('Invalid response from server');
      }
    } on DioException catch (e) {
      final message = e.response?.data?['message'] ?? 'Authentication failed';
      throw Exception(message);
    }
  }

  @override
  Future<AuthModel> getMe(String accessToken, String refreshToken) async {
    try {
      // The auth token is automatically injected by the AuthInterceptor.
      final response = await _dio.get('/auth/me');
      if (response.statusCode == 200 && response.data != null) {
        return AuthModel.fromMeJson(response.data, accessToken, refreshToken);
      } else {
        throw Exception('Failed to fetch user profile');
      }
    } on DioException catch (e) {
      final message = e.response?.data?['message'] ?? 'Failed to get current user profile';
      throw Exception(message);
    }
  }
}
