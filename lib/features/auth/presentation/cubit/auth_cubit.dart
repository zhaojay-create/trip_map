import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../domain/usecases/login.dart';
import '../../domain/usecases/logout.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final GetCurrentUser _getCurrentUser;
  final Login _login;
  final Logout _logout;

  AuthCubit({
    required GetCurrentUser getCurrentUser,
    required Login login,
    required Logout logout,
  })  : _getCurrentUser = getCurrentUser,
        _login = login,
        _logout = logout,
        super(AuthInitial());

  Future<void> checkAuth() async {
    emit(AuthLoading());
    try {
      final user = await _getCurrentUser();
      if (user != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> doLogin(String phone, String code) async {
    emit(AuthLoading());
    try {
      final user = await _login(phone, code);
      if (user != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(AuthError('验证码错误'));
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> doLogout() async {
    try {
      await _logout();
      emit(AuthUnauthenticated());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }
}
