import '../entities/guide.dart';
import '../repositories/guide_repository.dart';

class GetGuides {
  final GuideRepository repository;
  GetGuides(this.repository);

  Future<List<Guide>> call({String? city, String? keyword}) =>
      repository.getGuides(city: city, keyword: keyword);
}
