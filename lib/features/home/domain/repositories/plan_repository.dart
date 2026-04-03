import '../entities/travel_plan.dart';

abstract class PlanRepository {
  Future<TravelPlan?> getActivePlan();
  Future<TravelPlan> toggleStopComplete(TravelPlan plan, String stopId);
  Future<TravelPlan> togglePackingItem(TravelPlan plan, String itemId);
  Future<TravelPlan> addExpense(TravelPlan plan, Expense expense);
}
