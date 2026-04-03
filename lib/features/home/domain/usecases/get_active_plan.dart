import '../entities/travel_plan.dart';
import '../repositories/plan_repository.dart';

class GetActivePlan {
  final PlanRepository repository;
  GetActivePlan(this.repository);

  Future<TravelPlan?> call() => repository.getActivePlan();
}
