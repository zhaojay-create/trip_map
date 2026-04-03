import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/guide.dart';
import '../../domain/usecases/get_guides.dart';
import '../../domain/repositories/guide_repository.dart';
import 'explore_state.dart';

class ExploreCubit extends Cubit<ExploreState> {
  final GetGuides _getGuides;
  final GuideRepository _repository;

  ExploreCubit({
    required GetGuides getGuides,
    required GuideRepository repository,
  }) : _getGuides = getGuides,
       _repository = repository,
       super(ExploreInitial());

  Future<void> load() async {
    emit(ExploreLoading());
    try {
      final results = await Future.wait([
        _getGuides(),
        _repository.getVisitedCities(),
      ]);
      final guides = (results[0] as List).cast<Guide>();
      final cities = (results[1] as List).cast<String>();
      emit(ExploreLoaded(guides: guides, visitedCities: cities));
    } catch (e) {
      emit(ExploreError(e.toString()));
    }
  }

  Future<void> filterByCity(String? city) async {
    final current = state;
    if (current is! ExploreLoaded) return;
    try {
      final guides = await _getGuides(city: city);
      emit(
        current.copyWith(
          guides: guides,
          selectedCity: city,
          clearCity: city == null,
        ),
      );
    } catch (e) {
      emit(ExploreError(e.toString()));
    }
  }

  Future<void> search(String keyword) async {
    final current = state;
    if (current is! ExploreLoaded) return;
    try {
      final guides = await _getGuides(keyword: keyword);
      emit(current.copyWith(guides: guides, clearCity: true));
    } catch (e) {
      emit(ExploreError(e.toString()));
    }
  }

  Future<void> refresh() async => load();
}
