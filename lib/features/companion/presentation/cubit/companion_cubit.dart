import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_teams.dart';
import 'companion_state.dart';

class CompanionCubit extends Cubit<CompanionState> {
  final GetTeams _getTeams;

  CompanionCubit({required GetTeams getTeams})
      : _getTeams = getTeams,
        super(CompanionInitial());

  Future<void> load() async {
    emit(CompanionLoading());
    try {
      final teams = await _getTeams();
      emit(CompanionLoaded(teams));
    } catch (e) {
      emit(CompanionError(e.toString()));
    }
  }

  Future<void> filterByDestination(String? destination) async {
    emit(CompanionLoading());
    try {
      final teams = await _getTeams(destination: destination);
      emit(CompanionLoaded(teams));
    } catch (e) {
      emit(CompanionError(e.toString()));
    }
  }

  Future<void> refresh() async => load();
}
