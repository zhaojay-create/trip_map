import '../entities/team.dart';
import '../repositories/team_repository.dart';

class GetTeams {
  final TeamRepository repository;
  GetTeams(this.repository);

  Future<List<Team>> call({String? destination, String? style}) =>
      repository.getTeams(destination: destination, style: style);
}
