import '../entities/travel_plan.dart';
import '../repositories/plan_repository.dart';

class AddExpense {
  final PlanRepository repository;
  AddExpense(this.repository);

  Future<TravelPlan> call(TravelPlan plan, Expense expense) =>
      repository.addExpense(plan, expense);
}
