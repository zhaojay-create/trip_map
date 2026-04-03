import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:get_it/get_it.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/domain/entities/user.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GetIt.I<ProfileCubit>()..load(),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('我的'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          return switch (state) {
            ProfileInitial() || ProfileLoading() =>
              const Center(child: CircularProgressIndicator()),
            ProfileNotLoggedIn() => _buildLoginPrompt(context),
            ProfileError(:final message) =>
              Center(child: Text('加载失败: $message')),
            ProfileLoaded(:final user) => _buildProfile(context, user),
          };
        },
      ),
    );
  }

  Widget _buildLoginPrompt(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.account_circle, size: 80, color: AppTheme.textSecondary),
          const SizedBox(height: 16),
          const Text('登录后查看个人信息', style: TextStyle(color: AppTheme.textSecondary)),
          const SizedBox(height: 16),
          FilledButton(onPressed: () {}, child: const Text('立即登录')),
        ],
      ),
    );
  }

  Widget _buildProfile(BuildContext context, User user) {
    return ListView(
      children: [
        _buildUserHeader(user),
        _buildStatsRow(user),
        const SizedBox(height: 8),
        _buildMenuSection(context, user),
      ],
    );
  }

  Widget _buildUserHeader(User user) {
    return Container(
      padding: const EdgeInsets.all(20),
      color: AppTheme.surfaceColor,
      child: Row(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
            child: Text(user.nickname[0],
                style: const TextStyle(fontSize: 28, color: AppTheme.primaryColor)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(user.nickname,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    if (user.isVerified) ...[
                      const SizedBox(width: 6),
                      const Icon(Icons.verified, size: 18, color: AppTheme.primaryColor),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                if (user.bio != null)
                  Text(user.bio!,
                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.place, size: 14, color: AppTheme.textSecondary),
                    const SizedBox(width: 2),
                    Text(user.city ?? '未设置',
                        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                    const SizedBox(width: 12),
                    Text('Lv.${user.level}',
                        style: const TextStyle(color: AppTheme.primaryColor, fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(User user) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      color: AppTheme.surfaceColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatColumn('${user.citiesVisited}', '去过的城市'),
          _buildStatColumn('${user.guidesCount}', '发布攻略'),
          _buildStatColumn('${user.followersCount}', '粉丝'),
          _buildStatColumn('${user.followingCount}', '关注'),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String value, String label) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
      ],
    );
  }

  Widget _buildMenuSection(BuildContext context, User user) {
    return Column(
      children: [
        _buildMenuItem(Icons.account_balance_wallet, '我的钱包',
            trailing: '¥${user.walletBalance.toStringAsFixed(2)}',
            onTap: () => context.push('/wallet')),
        _buildMenuItem(Icons.bookmark_outline, '收藏的攻略', onTap: () {}),
        _buildMenuItem(Icons.history, '浏览历史', onTap: () {}),
        _buildMenuItem(Icons.star_outline, '我的评价', onTap: () {}),
        const SizedBox(height: 8),
        _buildMenuItem(Icons.headset_mic_outlined, '客服中心', onTap: () {}),
        _buildMenuItem(Icons.info_outline, '关于 TripMap', onTap: () {}),
      ],
    );
  }

  Widget _buildMenuItem(IconData icon, String title,
      {String? trailing, VoidCallback? onTap}) {
    return Container(
      color: AppTheme.surfaceColor,
      child: ListTile(
        leading: Icon(icon, color: AppTheme.primaryColor),
        title: Text(title),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (trailing != null)
              Text(trailing, style: const TextStyle(color: AppTheme.textSecondary)),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
