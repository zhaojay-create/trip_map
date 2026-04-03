import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class Login {
  final AuthRepository repository;
  Login(this.repository);

  Future<User?> call(String phone, String code) =>
      repository.login(phone, code);
}
