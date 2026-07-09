import 'package:recipe_app/features/auth/domain/entities/auth_user.dart';

abstract class AuthRepository {
  Future<AuthUser> login(String username, String password);
  Future<void> logout();
  Future<AuthUser?> checkAuthStatus();
  Future<AuthUser?> getCachedUser();
  Stream<bool> get authStatusStream;
}
