import '../../domain/entities/team.dart';
import '../../domain/repositories/team_repository.dart';
import '../datasources/team_remote_datasource.dart';

class TeamRepositoryImpl implements TeamRepository {
  final TeamRemoteDataSource remoteDataSource;

  TeamRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<Team>> getTeams({String? destination, String? style}) =>
      remoteDataSource.fetchTeams(destination: destination, style: style);

  @override
  Future<Team?> getTeamById(String id) =>
      remoteDataSource.fetchTeamById(id);

  @override
  Future<bool> applyToJoin(String teamId) =>
      remoteDataSource.applyToJoin(teamId);
}
