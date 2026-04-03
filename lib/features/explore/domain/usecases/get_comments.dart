import '../entities/comment.dart';
import '../repositories/guide_repository.dart';

class GetComments {
  final GuideRepository repository;
  GetComments(this.repository);

  Future<List<Comment>> call(String guideId) =>
      repository.getComments(guideId);
}
