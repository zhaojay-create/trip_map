import '../../domain/entities/guide.dart';
import '../../domain/entities/comment.dart';
import '../../domain/entities/footprint.dart';
import '../../domain/repositories/guide_repository.dart';
import '../datasources/guide_remote_datasource.dart';

class GuideRepositoryImpl implements GuideRepository {
  final GuideRemoteDataSource remoteDataSource;

  GuideRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<Guide>> getGuides({String? city, String? keyword}) =>
      remoteDataSource.fetchGuides(city: city, keyword: keyword);

  @override
  Future<Guide?> getGuideById(String id) =>
      remoteDataSource.fetchGuideById(id);

  @override
  Future<List<Comment>> getComments(String guideId) =>
      remoteDataSource.fetchComments(guideId);

  @override
  Future<List<Footprint>> getFootprints() =>
      remoteDataSource.fetchFootprints();

  @override
  Future<List<String>> getVisitedCities() =>
      remoteDataSource.fetchVisitedCities();
}
