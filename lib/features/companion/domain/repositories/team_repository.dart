import '../entities/team.dart';

abstract class TeamRepository {
  Future<List<Team>> getTeams({String? destination, String? style});
  Future<Team?> getTeamById(String id);
  Future<bool> applyToJoin(String teamId);
}
