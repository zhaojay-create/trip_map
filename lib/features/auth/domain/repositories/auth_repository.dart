import '../entities/user.dart';

abstract class AuthRepository {
  Future<User?> getCurrentUser();
  Future<User?> login(String phone, String code);
  Future<void> logout();
}
