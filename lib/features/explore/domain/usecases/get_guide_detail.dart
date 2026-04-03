import '../entities/guide.dart';
import '../repositories/guide_repository.dart';

class GetGuideDetail {
  final GuideRepository repository;
  GetGuideDetail(this.repository);

  Future<Guide?> call(String id) => repository.getGuideById(id);
}
