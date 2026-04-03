import '../../domain/entities/guide.dart';

sealed class ExploreState {}

final class ExploreInitial extends ExploreState {}

final class ExploreLoading extends ExploreState {}

final class ExploreLoaded extends ExploreState {
  final List<Guide> guides;
  final List<String> visitedCities;
  final String? selectedCity;

  ExploreLoaded({
    required this.guides,
    required this.visitedCities,
    this.selectedCity,
  });

  ExploreLoaded copyWith({
    List<Guide>? guides,
    List<String>? visitedCities,
    String? selectedCity,
    bool clearCity = false,
  }) {
    return ExploreLoaded(
      guides: guides ?? this.guides,
      visitedCities: visitedCities ?? this.visitedCities,
      selectedCity: clearCity ? null : (selectedCity ?? this.selectedCity),
    );
  }
}

final class ExploreError extends ExploreState {
  final String message;
  ExploreError(this.message);
}
