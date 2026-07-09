import 'dart:async';
import 'dart:convert';
import 'package:recipe_app/core/error/failures.dart';
import 'package:recipe_app/core/storage/secure_storage_service.dart';
import 'package:recipe_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:recipe_app/features/auth/data/models/auth_model.dart';
import 'package:recipe_app/features/auth/domain/entities/auth_user.dart';
import 'package:recipe_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final SecureStorageService _secureStorage;
  final SharedPreferences _prefs;

  final _authStatusController = StreamController<bool>.broadcast();

  AuthRepositoryImpl(this._remoteDataSource, this._secureStorage, this._prefs);

  static const String _userCacheKey = 'cached_user_profile';

  @override
  Stream<bool> get authStatusStream => _authStatusController.stream;

  @override
  Future<AuthUser> login(String username, String password) async {
    try {
      final authModel = await _remoteDataSource.login(username, password);

      await _secureStorage.saveAccessToken(authModel.accessToken);
      await _secureStorage.saveRefreshToken(authModel.refreshToken);
      await _prefs.setString(_userCacheKey, jsonEncode(authModel.toJson()));

      _authStatusController.add(true);
      return authModel;
    } catch (e) {
      throw AuthFailure(e.toString().replaceAll('Exception: ', ''));
    }
  }

  @override
  Future<void> logout() async {
    await _secureStorage.clearAll();
    await _prefs.remove(_userCacheKey);
    await _prefs.remove('cached_recipes'); // Clear cached recipes too
    _authStatusController.add(false);
  }

  @override
  Future<AuthUser?> checkAuthStatus() async {
    final accessToken = await _secureStorage.getAccessToken();
    final refreshToken = await _secureStorage.getRefreshToken();

    if (accessToken == null || refreshToken == null) {
      _authStatusController.add(false);
      return null;
    }

    try {
      final user = await _remoteDataSource.getMe(accessToken, refreshToken);
      await _prefs.setString(_userCacheKey, jsonEncode(user.toJson()));
      _authStatusController.add(true);
      return user;
    } catch (e) {
      // If it's a network issue (SocketException, timeout, etc.), use the cache
      final errStr = e.toString().toLowerCase();
      if (errStr.contains('socketexception') ||
          errStr.contains('handshake') ||
          errStr.contains('timeout') ||
          errStr.contains('connection')) {
        final cached = getCachedUserSync();
        if (cached != null) {
          _authStatusController.add(true);
          return cached;
        }
      }

      // If token expired and refresh also failed (causing getMe to fail)
      await logout();
      return null;
    }
  }

  @override
  Future<AuthUser?> getCachedUser() async {
    return getCachedUserSync();
  }

  AuthUser? getCachedUserSync() {
    final userStr = _prefs.getString(_userCacheKey);
    if (userStr != null) {
      try {
        final userJson = jsonDecode(userStr) as Map<String, dynamic>;
        return AuthModel.fromJson(userJson);
      } catch (_) {
        return null;
      }
    }
    return null;
  }
}
