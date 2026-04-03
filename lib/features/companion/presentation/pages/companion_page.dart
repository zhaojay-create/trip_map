import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/team.dart';
import '../cubit/companion_cubit.dart';
import '../cubit/companion_state.dart';

class CompanionPage extends StatelessWidget {
  const CompanionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GetIt.I<CompanionCubit>()..load(),
      child: const _CompanionView(),
    );
  }
}

class _CompanionView extends StatelessWidget {
  const _CompanionView();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('同行'),
          bottom: const TabBar(
            tabs: [Tab(text: '发现队伍'), Tab(text: '我的队伍')],
          ),
        ),
        body: TabBarView(
          children: [_DiscoverTab(), _MyTeamsTab()],
        ),
      ),
    );
  }
}

class _DiscoverTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CompanionCubit, CompanionState>(
      builder: (context, state) {
        return switch (state) {
          CompanionInitial() || CompanionLoading() =>
            const Center(child: CircularProgressIndicator()),
          CompanionError(:final message) =>
            Center(child: Text('加载失败: $message')),
          CompanionLoaded(:final teams) => _buildTeamsList(context, teams),
        };
      },
    );
  }

  Widget _buildTeamsList(BuildContext context, List<Team> teams) {
    if (teams.isEmpty) {
      return const Center(child: Text('暂无队伍'));
    }
    return RefreshIndicator(
      onRefresh: () => context.read<CompanionCubit>().refresh(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: teams.length,
        itemBuilder: (context, index) => _TeamCard(team: teams[index]),
      ),
    );
  }
}

class _MyTeamsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.group_outlined, size: 64, color: AppTheme.textSecondary),
          const SizedBox(height: 16),
          const Text('还没有加入任何队伍', style: TextStyle(color: AppTheme.textSecondary)),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add),
            label: const Text('发起招募'),
          ),
        ],
      ),
    );
  }
}

class _TeamCard extends StatelessWidget {
  final Team team;
  const _TeamCard({required this.team});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MM/dd');
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => context.push('/recruitment/${team.id}'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                    child: Text(team.creatorName[0],
                        style: const TextStyle(color: AppTheme.primaryColor)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(team.creatorName,
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text('${dateFormat.format(team.startDate)} 出发',
                            style: const TextStyle(
                                color: AppTheme.textSecondary, fontSize: 12)),
                      ],
                    ),
                  ),
                  _buildStatusBadge(team.status),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.place, size: 16, color: AppTheme.accentColor),
                  const SizedBox(width: 4),
                  Text(team.destination,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 8),
                  Text('${team.days}天',
                      style: const TextStyle(color: AppTheme.textSecondary)),
                ],
              ),
              const SizedBox(height: 8),
              Text(team.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14)),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (team.styleTags.isNotEmpty)
                    ...team.styleTags.take(2).map((tag) => Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color:
                                  AppTheme.primaryColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(tag,
                                style: const TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.primaryColor)),
                          ),
                        )),
                  const Spacer(),
                  Icon(Icons.group, size: 16, color: AppTheme.textSecondary),
                  const SizedBox(width: 4),
                  Text('${team.currentMembers}/${team.maxMembers}',
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 13)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(TeamStatus status) {
    final (label, color) = switch (status) {
      TeamStatus.recruiting => ('招募中', Colors.green),
      TeamStatus.full => ('已满员', Colors.orange),
      TeamStatus.traveling => ('旅行中', AppTheme.primaryColor),
      TeamStatus.finished => ('已结束', Colors.grey),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }
}
