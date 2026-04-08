import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import '../../domain/entities/guide.dart';
import '../../domain/entities/comment.dart';
import 'spot_detail_page.dart';
import '../cubit/guide_detail_cubit.dart';
import '../cubit/guide_detail_state.dart';

// ── Brand colours ──────────────────────────────────────────────────────
const _primary = Color(0xFF007AFF);
const _secondary = Color(0xFF5670D5);
const _tertiary = Color(0xFFA758B1);
const _neutral = Color(0xFF6C759E);
const _surface = Color(0xFFF5F7FF);
const _cardBg = Colors.white;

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
      builder: (context, state) => switch (state) {
        GuideDetailInitial() || GuideDetailLoading() => const Scaffold(
          backgroundColor: _surface,
          body: Center(child: CircularProgressIndicator(color: _primary)),
        ),
        GuideDetailNotFound() => Scaffold(
          appBar: AppBar(),
          body: const Center(child: Text('攻略不存在')),
        ),
        GuideDetailError(:final message) => Scaffold(
          appBar: AppBar(),
          body: Center(child: Text('加载失败: $message')),
        ),
        GuideDetailLoaded(:final guide, :final comments) => _GuideDetailBody(
          guide: guide,
          comments: comments,
        ),
      },
    );
  }
}

// ── Main body ──────────────────────────────────────────────────────────
class _GuideDetailBody extends StatefulWidget {
  final Guide guide;
  final List<Comment> comments;
  const _GuideDetailBody({required this.guide, required this.comments});

  @override
  State<_GuideDetailBody> createState() => _GuideDetailBodyState();
}

class _GuideDetailBodyState extends State<_GuideDetailBody> {
  final ScrollController _scrollController = ScrollController();
  // Hero image height — AppBar turns opaque after scrolling past this
  static const double _heroHeight = 340;
  bool _scrolledPast = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final past = _scrollController.offset > _heroHeight - kToolbarHeight - 20;
    if (past != _scrolledPast) setState(() => _scrolledPast = past);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final guide = widget.guide;
    final comments = widget.comments;

    return Scaffold(
      backgroundColor: _surface,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: _scrolledPast ? _cardBg : Colors.transparent,
        elevation: _scrolledPast ? 0.5 : 0,
        shadowColor: Colors.black.withValues(alpha: 0.12),
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: _scrolledPast
            ? SystemUiOverlayStyle.dark
            : SystemUiOverlayStyle.light,
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: _scrolledPast
              ? IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Color(0xFF1A1A2E),
                    size: 20,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                )
              : _CircleIconBtn(
                  icon: Icons.arrow_back_ios_new_rounded,
                  onTap: () => Navigator.of(context).pop(),
                ),
        ),
        title: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 200),
          style: TextStyle(
            color: _scrolledPast ? const Color(0xFF1A1A2E) : Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
          child: const Text('Travel Guide'),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: _ImportBtn(
              label: 'Import to My Plan',
              dark: _scrolledPast,
              onTap: () => _showImportSnack(context),
            ),
          ),
        ],
      ),
      // ── Bottom action bar ──
      bottomNavigationBar: _BottomBar(
        onImport: () => _showImportSnack(context),
      ),
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // Hero cover
          SliverToBoxAdapter(child: _HeroCover(guide: guide)),
          // Author row
          SliverToBoxAdapter(child: _AuthorRow(guide: guide)),
          // Section: The Itinerary
          SliverToBoxAdapter(
            child: _SectionHeader(
              label: 'The Itinerary',
              sub: '${guide.days} Days / ${guide.days - 1} Nights',
            ),
          ),
          // Steps
          if (guide.steps.isNotEmpty)
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) => _StepCard(step: guide.steps[i], index: i),
                childCount: guide.steps.length,
              ),
            ),
          // Section: Restaurants
          if (guide.restaurants.isNotEmpty) ...[
            const SliverToBoxAdapter(child: _SectionHeader(label: '美食推荐')),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) => _RestaurantCard(r: guide.restaurants[i]),
                childCount: guide.restaurants.length,
              ),
            ),
          ],
          // Section: Photo Spots
          if (guide.photoSpots.isNotEmpty) ...[
            const SliverToBoxAdapter(child: _SectionHeader(label: '拍照圣地')),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) => _PhotoSpotCard(spot: guide.photoSpots[i]),
                childCount: guide.photoSpots.length,
              ),
            ),
          ],
          // Section: Expenses
          if (guide.expenseItems.isNotEmpty) ...[
            const SliverToBoxAdapter(child: _SectionHeader(label: '费用预算')),
            SliverToBoxAdapter(child: _ExpenseSummary(guide: guide)),
          ],
          // Section: Comments
          if (comments.isNotEmpty) ...[
            const SliverToBoxAdapter(child: _SectionHeader(label: '旅行者评论')),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) => _CommentCard(comment: comments[i]),
                childCount: comments.length,
              ),
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  void _showImportSnack(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('已加入我的旅行计划 ✈️'),
        backgroundColor: _primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

// ── Hero Cover ─────────────────────────────────────────────────────────
class _HeroCover extends StatelessWidget {
  final Guide guide;
  const _HeroCover({required this.guide});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 340,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background placeholder gradient (replace with CachedNetworkImage)
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1A2980), Color(0xFF26D0CE)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // Skyline illustration placeholder
          Center(
            child: Icon(
              Icons.location_city,
              size: 120,
              color: Colors.white.withValues(alpha: 0.15),
            ),
          ),
          // Dark gradient overlay at bottom
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.45, 1.0],
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.82),
                  ],
                ),
              ),
            ),
          ),
          // Texts at bottom
          Positioned(
            left: 20,
            right: 20,
            bottom: 28,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // PREMIUM badge
                if (!guide.isFree)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [_secondary, _tertiary],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.workspace_premium,
                          size: 13,
                          color: Colors.white,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'PREMIUM GUIDE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                Text(
                  guide.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Author Row ─────────────────────────────────────────────────────────
class _AuthorRow extends StatelessWidget {
  final Guide guide;
  const _AuthorRow({required this.guide});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _cardBg,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: _secondary.withValues(alpha: 0.15),
            child: Text(
              guide.authorName[0],
              style: const TextStyle(
                color: _secondary,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  guide.authorName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                Text(
                  '${guide.city} · ${guide.likeCount} Followers',
                  style: const TextStyle(fontSize: 12, color: _neutral),
                ),
              ],
            ),
          ),
          // Follow button
          OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              foregroundColor: _primary,
              side: const BorderSide(color: _primary, width: 1.5),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Follow',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Section Header ─────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String label;
  final String? sub;
  const _SectionHeader({required this.label, this.sub});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1A1A2E),
              ),
            ),
          ),
          if (sub != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                sub!,
                style: const TextStyle(
                  fontSize: 11,
                  color: _primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Step Card ──────────────────────────────────────────────────────────
class _StepCard extends StatelessWidget {
  final GuideStep step;
  final int index;
  const _StepCard({required this.step, required this.index});

  static const _timeLabels = ['MORNING', 'AFTERNOON', 'EVENING', 'NIGHT'];
  static const _dayStarts = [1, 1, 2, 2, 3, 3];

  @override
  Widget build(BuildContext context) {
    final dayNum = index < _dayStarts.length
        ? _dayStarts[index]
        : (index ~/ 2) + 1;
    final timeLabel = _timeLabels[index % _timeLabels.length];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline
          Column(
            children: [
              _StepBadge(number: step.order),
              if (index < 10)
                Container(
                  width: 2,
                  height: 220,
                  color: _primary.withValues(alpha: 0.15),
                ),
            ],
          ),
          const SizedBox(width: 14),
          // Card
          Expanded(
            child: GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      SpotDetailPage(step: step, photoSpots: const []),
                ),
              ),
              child: Container(
                margin: const EdgeInsets.only(bottom: 0),
                decoration: BoxDecoration(
                  color: _cardBg,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: _primary.withValues(alpha: 0.07),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image placeholder
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                      child: Container(
                        height: 130,
                        color: _secondary.withValues(alpha: 0.08),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Center(
                              child: Icon(
                                Icons.image_outlined,
                                size: 48,
                                color: _secondary.withValues(alpha: 0.3),
                              ),
                            ),
                            // Duration + Day tags
                            Positioned(
                              bottom: 10,
                              left: 10,
                              child: Row(
                                children: [
                                  _MiniTag(
                                    icon: Icons.access_time_rounded,
                                    text: step.estimatedTime ?? '2 Hours',
                                    color: _secondary,
                                  ),
                                  const SizedBox(width: 6),
                                  _MiniTag(
                                    icon: Icons.wb_sunny_outlined,
                                    text: 'Day $dayNum · $timeLabel',
                                    color: _primary,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  step.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF1A1A2E),
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.place_outlined,
                                size: 18,
                                color: _primary,
                              ),
                            ],
                          ),
                          if (step.description != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              step.description!,
                              style: const TextStyle(
                                fontSize: 13,
                                color: _neutral,
                                height: 1.55,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    // Essential Tips
                    if (step.address != null || step.estimatedTime != null)
                      _EssentialTips(tips: _buildTips(step)),
                    const SizedBox(height: 14),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<String> _buildTips(GuideStep step) {
    final tips = <String>[];
    if (step.address != null) tips.add(step.address!);
    if (step.estimatedTime != null) tips.add('预计游览时间: ${step.estimatedTime}');
    return tips;
  }
}

class _StepBadge extends StatelessWidget {
  final int number;
  const _StepBadge({required this.number});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_primary, _secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: _primary.withValues(alpha: 0.35),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: Text(
          '$number',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  const _MiniTag({required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _EssentialTips extends StatelessWidget {
  final List<String> tips;
  const _EssentialTips({required this.tips});

  @override
  Widget build(BuildContext context) {
    if (tips.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _primary.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _primary.withValues(alpha: 0.12)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.lightbulb_outline_rounded,
                  size: 14,
                  color: _primary,
                ),
                const SizedBox(width: 6),
                const Text(
                  'Essential Tips',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...tips.map(
              (t) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '• ',
                      style: TextStyle(color: _neutral, fontSize: 12),
                    ),
                    Expanded(
                      child: Text(
                        t,
                        style: const TextStyle(
                          fontSize: 12,
                          color: _neutral,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Restaurant Card ────────────────────────────────────────────────────
class _RestaurantCard extends StatelessWidget {
  final Restaurant r;
  const _RestaurantCard({required this.r});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      child: Container(
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: _primary.withValues(alpha: 0.07),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.orange.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.restaurant_menu, color: Colors.orange),
          ),
          title: Text(
            r.name,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 2),
              Text(
                r.recommendedDishes.take(2).join(' · '),
                style: const TextStyle(fontSize: 12, color: _neutral),
              ),
              if (r.reason != null)
                Text(
                  r.reason!,
                  style: TextStyle(
                    fontSize: 11,
                    color: _neutral.withValues(alpha: 0.7),
                  ),
                ),
            ],
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '¥${r.avgPrice.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: _primary,
                ),
              ),
              const Text('/人', style: TextStyle(fontSize: 10, color: _neutral)),
            ],
          ),
          isThreeLine: true,
        ),
      ),
    );
  }
}

// ── Photo Spot Card ────────────────────────────────────────────────────
class _PhotoSpotCard extends StatelessWidget {
  final PhotoSpot spot;
  const _PhotoSpotCard({required this.spot});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      child: Container(
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: _tertiary.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _tertiary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.camera_alt_outlined,
                    color: _tertiary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    spot.location,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                ),
              ],
            ),
            if (spot.poseDescription != null) ...[
              const SizedBox(height: 10),
              _TipRow(
                icon: Icons.person_outline,
                label: '姿势',
                value: spot.poseDescription!,
              ),
            ],
            if (spot.bestTime != null)
              _TipRow(
                icon: Icons.schedule_outlined,
                label: '最佳时间',
                value: spot.bestTime!,
              ),
            if (spot.tip != null)
              _TipRow(
                icon: Icons.tips_and_updates_outlined,
                label: '技巧',
                value: spot.tip!,
              ),
          ],
        ),
      ),
    );
  }
}

class _TipRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _TipRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: _neutral),
          const SizedBox(width: 6),
          SizedBox(
            width: 56,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: _neutral,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF3A3A5C),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Expense Summary ────────────────────────────────────────────────────
class _ExpenseSummary extends StatelessWidget {
  final Guide guide;
  const _ExpenseSummary({required this.guide});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      child: Column(
        children: [
          // Total card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [_primary, _secondary]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '人均预算',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '参考总花费',
                        style: TextStyle(color: Colors.white54, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Text(
                  '¥${guide.avgCost.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // Expense items
          ...guide.expenseItems.map(
            (item) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: _cardBg,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: _primary.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ListTile(
                dense: true,
                leading: _ExpenseCategoryIcon(category: item.category),
                title: Text(
                  item.category,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                subtitle: Text(
                  item.description,
                  style: const TextStyle(fontSize: 12, color: _neutral),
                ),
                trailing: Text(
                  '¥${item.amount.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpenseCategoryIcon extends StatelessWidget {
  final String category;
  const _ExpenseCategoryIcon({required this.category});

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (category) {
      '交通' => (Icons.directions_transit_outlined, Colors.blue),
      '住宿' => (Icons.hotel_outlined, Colors.purple),
      '餐饮' => (Icons.restaurant_outlined, Colors.orange),
      '门票' => (Icons.confirmation_num_outlined, Colors.green),
      '购物' => (Icons.shopping_bag_outlined, Colors.pink),
      _ => (Icons.receipt_outlined, _neutral),
    };
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color, size: 18),
    );
  }
}

// ── Comment Card ───────────────────────────────────────────────────────
class _CommentCard extends StatelessWidget {
  final Comment comment;
  const _CommentCard({required this.comment});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      child: Container(
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: _primary.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: _secondary.withValues(alpha: 0.15),
                  child: Text(
                    comment.userName[0],
                    style: const TextStyle(
                      color: _secondary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        comment.userName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        _timeAgo(comment.createdAt),
                        style: const TextStyle(fontSize: 11, color: _neutral),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    const Icon(
                      Icons.favorite_outline,
                      size: 15,
                      color: _neutral,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${comment.likeCount}',
                      style: const TextStyle(fontSize: 12, color: _neutral),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              comment.content,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF3A3A5C),
                height: 1.55,
              ),
            ),
            // Replies
            if (comment.replies.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: comment.replies
                      .map(
                        (r) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${r.userName}: ',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                  color: _primary,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  r.content,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: _neutral,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inDays > 0) return '${diff.inDays}天前';
    if (diff.inHours > 0) return '${diff.inHours}小时前';
    return '刚刚';
  }
}

// ── Bottom Action Bar ──────────────────────────────────────────────────
class _BottomBar extends StatefulWidget {
  final VoidCallback onImport;
  const _BottomBar({required this.onImport});

  @override
  State<_BottomBar> createState() => _BottomBarState();
}

class _BottomBarState extends State<_BottomBar> {
  final TextEditingController _commentCtrl = TextEditingController();
  bool _hasText = false;
  bool _liked = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _commentCtrl.addListener(() {
      final has = _commentCtrl.text.trim().isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  void _sendComment() {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) return;
    _commentCtrl.clear();
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('已发送：$text'),
        backgroundColor: _primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _cardBg,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Row(
            children: [
              // ── Comment input ──
              Expanded(
                child: Container(
                  height: 42,
                  decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(21),
                    border: Border.all(color: _neutral.withValues(alpha: 0.18)),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 14),
                      const Icon(
                        Icons.edit_outlined,
                        size: 16,
                        color: _neutral,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: TextField(
                          controller: _commentCtrl,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF1A1A2E),
                          ),
                          decoration: const InputDecoration(
                            hintText: '写下你的评论…',
                            hintStyle: TextStyle(fontSize: 13, color: _neutral),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendComment(),
                        ),
                      ),
                      // Send button — only visible when there's text
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: _hasText
                            ? GestureDetector(
                                key: const ValueKey('send'),
                                onTap: _sendComment,
                                child: Container(
                                  margin: const EdgeInsets.all(5),
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: _primary,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Icon(
                                    Icons.send_rounded,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              )
                            : const SizedBox(key: ValueKey('empty'), width: 8),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // ── Like ──
              _BarIconBtn(
                icon: _liked
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: _liked ? Colors.redAccent : _neutral,
                onTap: () => setState(() => _liked = !_liked),
              ),
              const SizedBox(width: 4),
              // ── Bookmark ──
              _BarIconBtn(
                icon: _saved
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                color: _saved ? _secondary : _neutral,
                onTap: () => setState(() => _saved = !_saved),
              ),
              const SizedBox(width: 4),
              // ── Share ──
              _BarIconBtn(
                icon: Icons.share_outlined,
                color: _neutral,
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarIconBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _BarIconBtn({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 24, color: color),
      ),
    );
  }
}

// ── Transparent App Bar Circle Btn ─────────────────────────────────────
class _CircleIconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CircleIconBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.28),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 16),
      ),
    );
  }
}

// ── Import button in AppBar ────────────────────────────────────────────
class _ImportBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool dark;
  const _ImportBtn({
    required this.label,
    required this.onTap,
    this.dark = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: dark ? Colors.transparent : _primary,
          border: dark ? Border.all(color: _primary, width: 1.5) : null,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: dark ? _primary : Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
