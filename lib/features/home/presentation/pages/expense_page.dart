import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/travel_plan.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';

class ExpensePage extends StatelessWidget {
  const ExpensePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('记账本')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddExpenseDialog(context),
        child: const Icon(Icons.add),
      ),
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          if (state is! HomeLoaded) {
            return const Center(child: CircularProgressIndicator());
          }
          final expenses = state.plan.expenses;
          if (expenses.isEmpty) {
            return const Center(child: Text('暂无消费记录'));
          }
          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                color: AppTheme.primaryColor,
                width: double.infinity,
                child: Column(
                  children: [
                    const Text('总花费', style: TextStyle(color: Colors.white70, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text('¥${state.plan.totalExpense.toStringAsFixed(2)}',
                        style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: expenses.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final e = expenses[expenses.length - 1 - index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: _categoryColor(e.category).withValues(alpha: 0.1),
                        child: Icon(_categoryIcon(e.category), color: _categoryColor(e.category)),
                      ),
                      title: Text(e.note ?? e.category),
                      subtitle: Text(e.category),
                      trailing: Text('¥${e.amount.toStringAsFixed(0)}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showAddExpenseDialog(BuildContext context) {
    final categories = ['交通', '住宿', '餐饮', '门票', '购物', '其他'];
    String selectedCategory = categories.first;
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('添加消费'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: selectedCategory,
                items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setState(() => selectedCategory = v!),
                decoration: const InputDecoration(labelText: '类别'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: '金额', prefixText: '¥ '),
              ),
              const SizedBox(height: 8),
              TextField(controller: noteCtrl, decoration: const InputDecoration(labelText: '备注')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
            FilledButton(
              onPressed: () {
                final amount = double.tryParse(amountCtrl.text);
                if (amount == null || amount <= 0) return;
                context.read<HomeCubit>().addExpense(Expense(
                  id: 'e_${DateTime.now().millisecondsSinceEpoch}',
                  category: selectedCategory,
                  amount: amount,
                  note: noteCtrl.text.isEmpty ? null : noteCtrl.text,
                  date: DateTime.now(),
                ));
                Navigator.pop(ctx);
              },
              child: const Text('添加'),
            ),
          ],
        ),
      ),
    );
  }

  IconData _categoryIcon(String category) {
    return switch (category) {
      '交通' => Icons.directions_car,
      '住宿' => Icons.hotel,
      '餐饮' => Icons.restaurant,
      '门票' => Icons.confirmation_number,
      '购物' => Icons.shopping_bag,
      _ => Icons.receipt,
    };
  }

  Color _categoryColor(String category) {
    return switch (category) {
      '交通' => Colors.blue,
      '住宿' => Colors.purple,
      '餐饮' => Colors.orange,
      '门票' => Colors.green,
      '购物' => Colors.pink,
      _ => Colors.grey,
    };
  }
}
