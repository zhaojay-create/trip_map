import '../../domain/entities/travel_plan.dart';

sealed class HomeState {}

final class HomeInitial extends HomeState {}

final class HomeLoading extends HomeState {}

final class HomeLoaded extends HomeState {
  final TravelPlan plan;
  HomeLoaded(this.plan);
}

final class HomeEmpty extends HomeState {}

final class HomeError extends HomeState {
  final String message;
  HomeError(this.message);
}
