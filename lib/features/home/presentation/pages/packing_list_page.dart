import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/travel_plan.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';

class PackingListPage extends StatelessWidget {
  const PackingListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('行李清单')),
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          if (state is! HomeLoaded) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = state.plan.packingItems;
          final grouped = <String, List<PackingItem>>{};
          for (final item in items) {
            grouped.putIfAbsent(item.category, () => []).add(item);
          }
          final categories = grouped.keys.toList();
          final packed = items.where((i) => i.isPacked).length;

          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                color: AppTheme.surfaceColor,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('已收拾 $packed/${items.length}',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: SizedBox(
                        width: 120,
                        child: LinearProgressIndicator(
                          value: items.isEmpty ? 0 : packed / items.length,
                          minHeight: 8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final categoryItems = grouped[category]!;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                          child: Text(category,
                              style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textSecondary)),
                        ),
                        ...categoryItems.map((item) => CheckboxListTile(
                              title: Text(item.name,
                                  style: TextStyle(
                                      decoration: item.isPacked
                                          ? TextDecoration.lineThrough
                                          : null)),
                              value: item.isPacked,
                              onChanged: (_) => context
                                  .read<HomeCubit>()
                                  .togglePackingItem(item.id),
                            )),
                      ],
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
}
