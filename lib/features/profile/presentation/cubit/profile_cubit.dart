import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/domain/usecases/get_current_user.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final GetCurrentUser _getCurrentUser;

  ProfileCubit({required GetCurrentUser getCurrentUser})
      : _getCurrentUser = getCurrentUser,
        super(ProfileInitial());

  Future<void> load() async {
    emit(ProfileLoading());
    try {
      final user = await _getCurrentUser();
      if (user != null) {
        emit(ProfileLoaded(user));
      } else {
        emit(ProfileNotLoggedIn());
      }
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> refresh() async => load();
}
