import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/team.dart';
import '../cubit/recruitment_detail_cubit.dart';
import '../cubit/recruitment_detail_state.dart';

class RecruitmentDetailPage extends StatelessWidget {
  final String teamId;
  const RecruitmentDetailPage({super.key, required this.teamId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GetIt.I<RecruitmentDetailCubit>()..load(teamId),
      child: const _DetailView(),
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RecruitmentDetailCubit, RecruitmentDetailState>(
      builder: (context, state) {
        return switch (state) {
          RecruitmentDetailInitial() || RecruitmentDetailLoading() => Scaffold(
              appBar: AppBar(),
              body: const Center(child: CircularProgressIndicator()),
            ),
          RecruitmentDetailNotFound() => Scaffold(
              appBar: AppBar(),
              body: const Center(child: Text('队伍不存在')),
            ),
          RecruitmentDetailError(:final message) => Scaffold(
              appBar: AppBar(),
              body: Center(child: Text('加载失败: $message')),
            ),
          RecruitmentDetailLoaded(:final team) => _buildContent(context, team),
        };
      },
    );
  }

  Widget _buildContent(BuildContext context, Team team) {
    final dateFormat = DateFormat('yyyy年MM月dd日');
    return Scaffold(
      appBar: AppBar(title: Text('${team.destination}之旅')),
      bottomNavigationBar: team.status == TeamStatus.recruiting
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  onPressed: () async {
                    final ok = await context.read<RecruitmentDetailCubit>().apply(team.id);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(ok ? '申请已发送' : '申请失败')),
                      );
                    }
                  },
                  child: const Text('申请加入'),
                ),
              ),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                        child: Text(team.creatorName[0],
                            style: const TextStyle(color: AppTheme.primaryColor, fontSize: 18)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(team.creatorName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            Text('发起人', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  _buildInfoRow('目的地', team.destination),
                  _buildInfoRow('出发日期', dateFormat.format(team.startDate)),
                  _buildInfoRow('行程天数', '${team.days}天'),
                  _buildInfoRow('预算范围', '¥${team.budgetRange ?? "不限"}'),
                  if (team.genderPreference != null)
                    _buildInfoRow('性别偏好', team.genderPreference!),
                  _buildInfoRow('人数', '${team.currentMembers}/${team.maxMembers}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('行程描述', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(team.description, style: const TextStyle(fontSize: 14, height: 1.6)),
            ),
          ),
          if (team.styleTags.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text('旅行风格', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: team.styleTags.map((tag) => Chip(label: Text(tag))).toList(),
            ),
          ],
          const SizedBox(height: 16),
          Text('队伍成员 (${team.members.length})', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...team.members.map((m) => Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                    child: Text(m.nickname[0], style: const TextStyle(color: AppTheme.primaryColor)),
                  ),
                  title: Text(m.nickname),
                  trailing: m.isCreator
                      ? Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.amber.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text('队长', style: TextStyle(fontSize: 12, color: Colors.amber)),
                        )
                      : null,
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 80, child: Text(label, style: const TextStyle(color: AppTheme.textSecondary))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}
