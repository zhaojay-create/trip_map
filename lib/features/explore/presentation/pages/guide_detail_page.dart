import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/guide.dart';
import '../../domain/entities/comment.dart';
import '../cubit/guide_detail_cubit.dart';
import '../cubit/guide_detail_state.dart';

class GuideDetailPage extends StatelessWidget {
  final String guideId;
  const GuideDetailPage({super.key, required this.guideId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GetIt.I<GuideDetailCubit>()..load(guideId),
      child: const _GuideDetailView(),
    );
  }
}

class _GuideDetailView extends StatelessWidget {
  const _GuideDetailView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GuideDetailCubit, GuideDetailState>(
      builder: (context, state) {
        return switch (state) {
          GuideDetailInitial() || GuideDetailLoading() => Scaffold(
              appBar: AppBar(),
              body: const Center(child: CircularProgressIndicator()),
            ),
          GuideDetailNotFound() => Scaffold(
              appBar: AppBar(),
              body: const Center(child: Text('攻略不存在')),
            ),
          GuideDetailError(:final message) => Scaffold(
              appBar: AppBar(),
              body: Center(child: Text('加载失败: $message')),
            ),
          GuideDetailLoaded(:final guide, :final comments) =>
            _buildContent(context, guide, comments),
        };
      },
    );
  }

  Widget _buildContent(BuildContext context, Guide guide, List<Comment> comments) {
    return Scaffold(
      appBar: AppBar(title: Text(guide.title)),
      body: DefaultTabController(
        length: 5,
        child: NestedScrollView(
          headerSliverBuilder: (context, _) => [
            SliverToBoxAdapter(child: _buildHeader(guide)),
            const SliverToBoxAdapter(
              child: TabBar(
                isScrollable: true,
                tabs: [
                  Tab(text: '行程'),
                  Tab(text: '美食'),
                  Tab(text: '拍照'),
                  Tab(text: '费用'),
                  Tab(text: '评论'),
                ],
              ),
            ),
          ],
          body: TabBarView(
            children: [
              _buildStepsTab(guide.steps),
              _buildRestaurantsTab(guide.restaurants),
              _buildPhotoSpotsTab(guide.photoSpots),
              _buildExpensesTab(guide.expenseItems, guide.avgCost),
              _buildCommentsTab(comments),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Guide guide) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                child: Text(guide.authorName[0],
                    style: const TextStyle(color: AppTheme.primaryColor)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(guide.authorName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text('${guide.city} · ${guide.days}天 · 人均¥${guide.avgCost.toStringAsFixed(0)}',
                        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(Icons.favorite, '${guide.likeCount}', AppTheme.accentColor),
              _buildStatItem(Icons.bookmark, '${guide.collectCount}', Colors.amber),
              _buildStatItem(Icons.comment, '${guide.commentCount}', AppTheme.primaryColor),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildStepsTab(List<GuideStep> steps) {
    if (steps.isEmpty) return const Center(child: Text('暂无行程'));
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: steps.length,
      itemBuilder: (context, index) {
        final step = steps[index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppTheme.primaryColor,
                  child: Text('${step.order}', style: const TextStyle(color: Colors.white, fontSize: 12)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(step.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      if (step.estimatedTime != null)
                        Text('预计 ${step.estimatedTime}', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                      if (step.description != null) ...[
                        const SizedBox(height: 4),
                        Text(step.description!, style: const TextStyle(fontSize: 14)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRestaurantsTab(List<Restaurant> restaurants) {
    if (restaurants.isEmpty) return const Center(child: Text('暂无美食推荐'));
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: restaurants.length,
      itemBuilder: (context, index) {
        final r = restaurants[index];
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.orange.withValues(alpha: 0.1),
              child: const Icon(Icons.restaurant, color: Colors.orange),
            ),
            title: Text(r.name),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('推荐: ${r.recommendedDishes.join(', ')}', style: const TextStyle(fontSize: 12)),
                if (r.reason != null) Text(r.reason!, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
              ],
            ),
            trailing: Text('¥${r.avgPrice.toStringAsFixed(0)}/人', style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold)),
            isThreeLine: true,
          ),
        );
      },
    );
  }

  Widget _buildPhotoSpotsTab(List<PhotoSpot> spots) {
    if (spots.isEmpty) return const Center(child: Text('暂无拍照点'));
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: spots.length,
      itemBuilder: (context, index) {
        final spot = spots[index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.camera_alt, color: AppTheme.accentColor),
                    const SizedBox(width: 8),
                    Text(spot.location, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                const SizedBox(height: 8),
                if (spot.poseDescription != null)
                  _buildSpotInfo('姿势', spot.poseDescription!),
                if (spot.bestTime != null)
                  _buildSpotInfo('最佳时间', spot.bestTime!),
                if (spot.tip != null)
                  _buildSpotInfo('技巧', spot.tip!),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSpotInfo(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 64,
            child: Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }

  Widget _buildExpensesTab(List<GuideExpenseItem> items, double avgCost) {
    if (items.isEmpty) return const Center(child: Text('暂无费用明细'));
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: AppTheme.primaryColor,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text('人均预算', style: TextStyle(color: Colors.white70)),
                Text('¥${avgCost.toStringAsFixed(0)}',
                    style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        ...items.map((item) => Card(
              child: ListTile(
                title: Text(item.category),
                subtitle: Text(item.description),
                trailing: Text('¥${item.amount.toStringAsFixed(0)}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            )),
      ],
    );
  }

  Widget _buildCommentsTab(List<Comment> comments) {
    if (comments.isEmpty) return const Center(child: Text('暂无评论'));
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: comments.length,
      itemBuilder: (context, index) {
        final c = comments[index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(radius: 16, backgroundColor: AppTheme.backgroundColor,
                        child: Text(c.userName[0], style: const TextStyle(fontSize: 12))),
                    const SizedBox(width: 8),
                    Expanded(child: Text(c.userName, style: const TextStyle(fontWeight: FontWeight.bold))),
                    Icon(Icons.favorite_border, size: 16, color: AppTheme.textSecondary),
                    const SizedBox(width: 4),
                    Text('${c.likeCount}', style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(c.content),
                if (c.replies.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.backgroundColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: c.replies.map((r) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${r.userName}: ', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            Expanded(child: Text(r.content, style: const TextStyle(fontSize: 13))),
                          ],
                        ),
                      )).toList(),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
