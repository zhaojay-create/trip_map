import '../../domain/entities/team.dart';

sealed class CompanionState {}

final class CompanionInitial extends CompanionState {}

final class CompanionLoading extends CompanionState {}

final class CompanionLoaded extends CompanionState {
  final List<Team> teams;
  CompanionLoaded(this.teams);
}

final class CompanionError extends CompanionState {
  final String message;
  CompanionError(this.message);
}
