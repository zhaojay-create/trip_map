import '../entities/guide.dart';
import '../entities/comment.dart';
import '../entities/footprint.dart';

abstract class GuideRepository {
  Future<List<Guide>> getGuides({String? city, String? keyword});
  Future<Guide?> getGuideById(String id);
  Future<List<Comment>> getComments(String guideId);
  Future<List<Footprint>> getFootprints();
  Future<List<String>> getVisitedCities();
}
