import '../repositories/team_repository.dart';

class ApplyToJoin {
  final TeamRepository repository;
  ApplyToJoin(this.repository);

  Future<bool> call(String teamId) => repository.applyToJoin(teamId);
}
