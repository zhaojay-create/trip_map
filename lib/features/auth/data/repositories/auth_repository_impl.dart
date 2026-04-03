import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl(this.remoteDataSource);

  @override
  Future<User?> getCurrentUser() => remoteDataSource.fetchCurrentUser();

  @override
  Future<User?> login(String phone, String code) =>
      remoteDataSource.login(phone, code);

  @override
  Future<void> logout() => remoteDataSource.logout();
}
