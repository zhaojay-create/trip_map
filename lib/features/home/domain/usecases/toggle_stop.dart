import '../entities/travel_plan.dart';
import '../repositories/plan_repository.dart';

class ToggleStop {
  final PlanRepository repository;
  ToggleStop(this.repository);

  Future<TravelPlan> call(TravelPlan plan, String stopId) =>
      repository.toggleStopComplete(plan, stopId);
}
