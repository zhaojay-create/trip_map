import '../../domain/entities/travel_plan.dart';
import '../../domain/repositories/plan_repository.dart';
import '../datasources/plan_remote_datasource.dart';

class PlanRepositoryImpl implements PlanRepository {
  final PlanRemoteDataSource remoteDataSource;

  PlanRepositoryImpl(this.remoteDataSource);

  @override
  Future<TravelPlan?> getActivePlan() => remoteDataSource.fetchActivePlan();

  @override
  Future<TravelPlan> toggleStopComplete(TravelPlan plan, String stopId) =>
      remoteDataSource.toggleStopComplete(plan, stopId);

  @override
  Future<TravelPlan> togglePackingItem(TravelPlan plan, String itemId) =>
      remoteDataSource.togglePackingItem(plan, itemId);

  @override
  Future<TravelPlan> addExpense(TravelPlan plan, Expense expense) =>
      remoteDataSource.addExpense(plan, expense);
}
