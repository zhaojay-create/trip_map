import '../../domain/entities/team.dart';

sealed class RecruitmentDetailState {}

final class RecruitmentDetailInitial extends RecruitmentDetailState {}

final class RecruitmentDetailLoading extends RecruitmentDetailState {}

final class RecruitmentDetailLoaded extends RecruitmentDetailState {
  final Team team;
  RecruitmentDetailLoaded(this.team);
}

final class RecruitmentDetailNotFound extends RecruitmentDetailState {}

final class RecruitmentDetailError extends RecruitmentDetailState {
  final String message;
  RecruitmentDetailError(this.message);
}
