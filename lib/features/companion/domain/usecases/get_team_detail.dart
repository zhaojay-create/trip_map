import '../entities/team.dart';
import '../repositories/team_repository.dart';

class GetTeamDetail {
  final TeamRepository repository;
  GetTeamDetail(this.repository);

  Future<Team?> call(String id) => repository.getTeamById(id);
}
