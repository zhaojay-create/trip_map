import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:get_it/get_it.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/travel_plan.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GetIt.I<HomeCubit>()..loadPlan(),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('我的行程')),
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          return switch (state) {
            HomeInitial() ||
            HomeLoading() => const Center(child: CircularProgressIndicator()),
            HomeEmpty() => _buildEmpty(context),
            HomeError(:final message) => Center(child: Text('加载失败: $message')),
            HomeLoaded(:final plan) => _buildContent(context, plan),
          };
        },
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.flight_takeoff, size: 64, color: AppTheme.textSecondary),
          const SizedBox(height: 16),
          const Text(
            '还没有旅行计划',
            style: TextStyle(fontSize: 18, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add),
            label: const Text('创建旅行计划'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, TravelPlan plan) {
    return RefreshIndicator(
      onRefresh: () => context.read<HomeCubit>().loadPlan(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildPlanHeader(context, plan),
          const SizedBox(height: 16),
          _buildProgressCard(plan),
          const SizedBox(height: 16),
          _buildQuickActions(context),
          const SizedBox(height: 16),
          _buildStopsList(context, plan),
        ],
      ),
    );
  }

  Widget _buildPlanHeader(BuildContext context, TravelPlan plan) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 160,
            width: double.infinity,
            color: AppTheme.primaryColor.withValues(alpha: 0.1),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.flight,
                    size: 48,
                    color: AppTheme.primaryColor,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    plan.city,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plan.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${plan.startDate.month}月${plan.startDate.day}日 出发 · ${plan.days}天',
                  style: const TextStyle(color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(TravelPlan plan) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '行程进度',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${plan.completedStops}/${plan.stops.length}',
                  style: const TextStyle(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: plan.progress,
                minHeight: 8,
                backgroundColor: AppTheme.backgroundColor,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStat('已花费', '¥${plan.totalExpense.toStringAsFixed(0)}'),
                _buildStat('已打卡', '${plan.completedStops}个'),
                _buildStat(
                  '行李',
                  '${plan.packingItems.where((i) => i.isPacked).length}/${plan.packingItems.length}',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ActionCard(
            icon: Icons.checklist,
            label: '行李清单',
            color: Colors.orange,
            onTap: () => context.push('/packing-list'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionCard(
            icon: Icons.receipt_long,
            label: '记账本',
            color: Colors.green,
            onTap: () => context.push('/expenses'),
          ),
        ),
      ],
    );
  }

  Widget _buildStopsList(BuildContext context, TravelPlan plan) {
    final grouped = <int, List<PlanStop>>{};
    for (final s in plan.stops) {
      grouped.putIfAbsent(s.dayIndex, () => []).add(s);
    }
    final sortedDays = grouped.keys.toList()..sort();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '行程安排',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...sortedDays.map(
          (day) => _buildDaySection(context, day, grouped[day]!),
        ),
      ],
    );
  }

  Widget _buildDaySection(BuildContext context, int day, List<PlanStop> stops) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            'Day $day',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
          ),
        ),
        ...stops.map((stop) => _buildStopTile(context, stop)),
      ],
    );
  }

  Widget _buildStopTile(BuildContext context, PlanStop stop) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: stop.isCompleted
              ? Colors.green
              : AppTheme.backgroundColor,
          child: Icon(
            stop.isCompleted ? Icons.check : Icons.place,
            color: stop.isCompleted ? Colors.white : AppTheme.textSecondary,
          ),
        ),
        title: Text(
          stop.name,
          style: TextStyle(
            decoration: stop.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: stop.note != null
            ? Text(stop.note!, maxLines: 1, overflow: TextOverflow.ellipsis)
            : null,
        trailing: IconButton(
          icon: Icon(
            stop.isCompleted ? Icons.undo : Icons.check_circle_outline,
          ),
          onPressed: () => context.read<HomeCubit>().toggleStop(stop.id),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, size: 32, color: color),
              const SizedBox(height: 8),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }
}
