import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/travel_plan.dart';
import '../../domain/usecases/get_active_plan.dart';
import '../../domain/usecases/toggle_stop.dart';
import '../../domain/usecases/toggle_packing_item.dart';
import '../../domain/usecases/add_expense.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final GetActivePlan _getActivePlan;
  final ToggleStop _toggleStop;
  final TogglePackingItem _togglePackingItem;
  final AddExpense _addExpense;

  HomeCubit({
    required GetActivePlan getActivePlan,
    required ToggleStop toggleStop,
    required TogglePackingItem togglePackingItem,
    required AddExpense addExpense,
  })  : _getActivePlan = getActivePlan,
        _toggleStop = toggleStop,
        _togglePackingItem = togglePackingItem,
        _addExpense = addExpense,
        super(HomeInitial());

  Future<void> loadPlan() async {
    emit(HomeLoading());
    try {
      final plan = await _getActivePlan();
      if (plan == null) {
        emit(HomeEmpty());
      } else {
        emit(HomeLoaded(plan));
      }
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  Future<void> toggleStop(String stopId) async {
    final current = state;
    if (current is! HomeLoaded) return;
    try {
      final updated = await _toggleStop(current.plan, stopId);
      emit(HomeLoaded(updated));
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  Future<void> togglePackingItem(String itemId) async {
    final current = state;
    if (current is! HomeLoaded) return;
    try {
      final updated = await _togglePackingItem(current.plan, itemId);
      emit(HomeLoaded(updated));
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  Future<void> addExpense(Expense expense) async {
    final current = state;
    if (current is! HomeLoaded) return;
    try {
      final updated = await _addExpense(current.plan, expense);
      emit(HomeLoaded(updated));
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }
}
