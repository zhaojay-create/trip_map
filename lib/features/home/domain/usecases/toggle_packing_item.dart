import '../entities/travel_plan.dart';
import '../repositories/plan_repository.dart';

class TogglePackingItem {
  final PlanRepository repository;
  TogglePackingItem(this.repository);

  Future<TravelPlan> call(TravelPlan plan, String itemId) =>
      repository.togglePackingItem(plan, itemId);
}
