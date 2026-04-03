import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_team_detail.dart';
import '../../domain/usecases/apply_to_join.dart';
import 'recruitment_detail_state.dart';

class RecruitmentDetailCubit extends Cubit<RecruitmentDetailState> {
  final GetTeamDetail _getTeamDetail;
  final ApplyToJoin _applyToJoin;

  RecruitmentDetailCubit({
    required GetTeamDetail getTeamDetail,
    required ApplyToJoin applyToJoin,
  })  : _getTeamDetail = getTeamDetail,
        _applyToJoin = applyToJoin,
        super(RecruitmentDetailInitial());

  Future<void> load(String teamId) async {
    emit(RecruitmentDetailLoading());
    try {
      final team = await _getTeamDetail(teamId);
      if (team == null) {
        emit(RecruitmentDetailNotFound());
      } else {
        emit(RecruitmentDetailLoaded(team));
      }
    } catch (e) {
      emit(RecruitmentDetailError(e.toString()));
    }
  }

  Future<bool> apply(String teamId) async {
    try {
      return await _applyToJoin(teamId);
    } catch (e) {
      return false;
    }
  }
}
