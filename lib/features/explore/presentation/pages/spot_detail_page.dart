import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../domain/entities/guide.dart';

// ── Color palette (shared with guide_detail_page) ──────────────────────
const _primary   = Color(0xFF007AFF);
const _secondary = Color(0xFF5670D5);
const _tertiary  = Color(0xFFA758B1);
const _neutral   = Color(0xFF6C759E);
const _surface   = Color(0xFFF5F7FF);
const _cardBg    = Colors.white;

// ── Entry point ────────────────────────────────────────────────────────
class SpotDetailPage extends StatelessWidget {
  final GuideStep step;
  final List<PhotoSpot> photoSpots;

  const SpotDetailPage({
    super.key,
    required this.step,
    required this.photoSpots,
  });

  @override
  Widget build(BuildContext context) {
    return _SpotDetailBody(step: step, photoSpots: photoSpots);
  }
}

// ── Body ───────────────────────────────────────────────────────────────
class _SpotDetailBody extends StatefulWidget {
  final GuideStep step;
  final List<PhotoSpot> photoSpots;
  const _SpotDetailBody({required this.step, required this.photoSpots});

  @override
  State<_SpotDetailBody> createState() => _SpotDetailBodyState();
}

class _SpotDetailBodyState extends State<_SpotDetailBody>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;
  final ScrollController _scrollController = ScrollController();
  static const double _heroHeight = 280;
  bool _scrolledPast = false;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final past = _scrollController.offset > _heroHeight - kToolbarHeight - 20;
    if (past != _scrolledPast) setState(() => _scrolledPast = past);
  }

  @override
  void dispose() {
    _tab.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.step;

    return Scaffold(
      backgroundColor: _surface,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: _scrolledPast ? _cardBg : Colors.transparent,
        elevation: _scrolledPast ? 0.5 : 0,
        shadowColor: Colors.black.withValues(alpha: 0.12),
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle:
            _scrolledPast ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: _scrolledPast
              ? IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded,
                      color: Color(0xFF1A1A2E), size: 20),
                  onPressed: () => Navigator.of(context).pop(),
                )
              : _CircleBackBtn(onTap: () => Navigator.of(context).pop()),
        ),
        title: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 200),
          style: TextStyle(
            color: _scrolledPast ? const Color(0xFF1A1A2E) : Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 17,
          ),
          child: Text(step.name),
        ),
        bottom: _scrolledPast
            ? PreferredSize(
                preferredSize: const Size.fromHeight(44),
                child: _buildTabBar(opaque: true),
              )
            : null,
      ),
      body: NestedScrollView(
        controller: _scrollController,
        headerSliverBuilder: (context, _) => [
          // Hero image
          SliverToBoxAdapter(child: _HeroBanner(step: step)),
          // Sticky tab bar (only when not in AppBar)
          if (!_scrolledPast)
            SliverPersistentHeader(
              pinned: true,
              delegate: _TabBarDelegate(child: _buildTabBar(opaque: false)),
            ),
        ],
        body: TabBarView(
          controller: _tab,
          children: [
            _RouteTab(step: step),
            _PhotoTab(photoSpots: widget.photoSpots, stepName: step.name),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar({required bool opaque}) {
    return Container(
      color: opaque ? _cardBg : _cardBg,
      child: TabBar(
        controller: _tab,
        labelColor: _primary,
        unselectedLabelColor: _neutral,
        indicatorColor: _primary,
        indicatorWeight: 3,
        labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        unselectedLabelStyle:
            const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
        tabs: const [
          Tab(text: '具体线路'),
          Tab(text: '拍照打卡'),
        ],
      ),
    );
  }
}

// ── Hero banner ────────────────────────────────────────────────────────
class _HeroBanner extends StatelessWidget {
  final GuideStep step;
  const _HeroBanner({required this.step});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 280,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background — gradient placeholder
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1A1A2E), Color(0xFF16213E), Color(0xFF0F3460)],
              ),
            ),
          ),
          // Subtle grid pattern
          Opacity(
            opacity: 0.06,
            child: Image.network(
              'https://www.transparenttextures.com/patterns/diagmonds.png',
              repeat: ImageRepeat.repeat,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
          // Content
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 40, 20, 24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xCC000000)],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Order badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Stop ${step.order}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    step.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  if (step.address != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.place_outlined,
                            color: Colors.white70, size: 14),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            step.address!,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Tab 1: 具体线路 ─────────────────────────────────────────────────────
class _RouteTab extends StatelessWidget {
  final GuideStep step;
  const _RouteTab({required this.step});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        // Overview card
        _InfoCard(
          icon: Icons.info_outline_rounded,
          title: '地点简介',
          child: Text(
            step.description ?? '暂无简介，快来探索这个神奇的地方吧！',
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF3A3A5C),
              height: 1.7,
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Time & address info
        _InfoCard(
          icon: Icons.route_outlined,
          title: '行程信息',
          child: Column(
            children: [
              if (step.estimatedTime != null)
                _RouteRow(
                  icon: Icons.access_time_rounded,
                  label: '预计游览时间',
                  value: step.estimatedTime!,
                ),
              if (step.address != null) ...[
                const SizedBox(height: 10),
                _RouteRow(
                  icon: Icons.place_outlined,
                  label: '地址',
                  value: step.address!,
                ),
              ],
              if (step.latitude != null && step.longitude != null) ...[
                const SizedBox(height: 10),
                _RouteRow(
                  icon: Icons.my_location_outlined,
                  label: '坐标',
                  value:
                      '${step.latitude!.toStringAsFixed(4)}, ${step.longitude!.toStringAsFixed(4)}',
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Travel tips
        _InfoCard(
          icon: Icons.lightbulb_outline_rounded,
          title: '游览攻略',
          child: Column(
            children: [
              _TipItem(
                number: 1,
                text: '建议早晨前往，人少且光线柔和，适合拍照留念。',
              ),
              const SizedBox(height: 10),
              _TipItem(
                number: 2,
                text: '准备舒适的步行鞋，景区内步行路程较长。',
              ),
              const SizedBox(height: 10),
              _TipItem(
                number: 3,
                text: '携带足够的饮用水和防晒用品，尤其是夏季出行。',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Map placeholder
        _InfoCard(
          icon: Icons.map_outlined,
          title: '位置地图',
          child: Container(
            height: 160,
            decoration: BoxDecoration(
              color: _secondary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.map_outlined,
                      size: 40, color: _secondary.withValues(alpha: 0.4)),
                  const SizedBox(height: 8),
                  Text(
                    '地图加载中…',
                    style: TextStyle(
                        fontSize: 13,
                        color: _neutral.withValues(alpha: 0.6)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Tab 2: 拍照打卡 ─────────────────────────────────────────────────────
class _PhotoTab extends StatelessWidget {
  final List<PhotoSpot> photoSpots;
  final String stepName;
  const _PhotoTab({required this.photoSpots, required this.stepName});

  @override
  Widget build(BuildContext context) {
    final spots = photoSpots.isNotEmpty
        ? photoSpots
        : _mockSpots(stepName); // fallback mock data

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      itemCount: spots.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, i) => _PhotoSpotCard(spot: spots[i], index: i),
    );
  }

  List<PhotoSpot> _mockSpots(String name) => [
        PhotoSpot(
          id: 'm1',
          location: '$name 正门广场',
          bestTime: '清晨 07:00–09:00',
          tip: '与标志性建筑物正面对齐，使用广角镜头拍摄全景，效果最佳。',
          poseDescription: '面朝镜头，双臂自然展开，让背景建筑完整呈现在画面中。',
        ),
        PhotoSpot(
          id: 'm2',
          location: '$name 园内小径',
          bestTime: '下午 15:00–17:00',
          tip: '利用树荫与光影效果，拍出梦幻的自然光照片。',
          poseDescription: '侧身行走，回眸一笑，营造漫步于林间小道的意境。',
        ),
        PhotoSpot(
          id: 'm3',
          location: '$name 观景台',
          bestTime: '日落 18:00–19:30',
          tip: '日落时分颜色最为丰富，黄金色调与天空形成绝佳对比。',
          poseDescription: '站在栏杆旁俯瞰全景，让城市轮廓与天空构成完美剪影。',
        ),
      ];
}

class _PhotoSpotCard extends StatelessWidget {
  final PhotoSpot spot;
  final int index;
  const _PhotoSpotCard({required this.spot, required this.index});

  static const _gradients = [
    [Color(0xFF5670D5), Color(0xFFA758B1)],
    [Color(0xFF007AFF), Color(0xFF5670D5)],
    [Color(0xFFA758B1), Color(0xFF007AFF)],
  ];

  @override
  Widget build(BuildContext context) {
    final grad = _gradients[index % _gradients.length];
    return Container(
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(18),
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
          // Image header with gradient
          ClipRRect(
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(18)),
            child: Container(
              height: 140,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: grad,
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Center(
                    child: Icon(
                      Icons.camera_alt_outlined,
                      size: 52,
                      color: Colors.white.withValues(alpha: 0.25),
                    ),
                  ),
                  // Badge
                  Positioned(
                    top: 12,
                    left: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '机位 ${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  // Best time badge
                  if (spot.bestTime != null)
                    Positioned(
                      bottom: 12,
                      right: 14,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.schedule_rounded,
                                size: 12, color: Colors.white),
                            const SizedBox(width: 4),
                            Text(
                              spot.bestTime!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Location name
                Row(
                  children: [
                    const Icon(Icons.place_rounded,
                        size: 16, color: _primary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        spot.location,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1A1A2E),
                        ),
                      ),
                    ),
                  ],
                ),
                if (spot.tip != null) ...[
                  const SizedBox(height: 10),
                  _TipBlock(
                    icon: Icons.tips_and_updates_outlined,
                    label: '拍摄技巧',
                    color: _secondary,
                    text: spot.tip!,
                  ),
                ],
                if (spot.poseDescription != null) ...[
                  const SizedBox(height: 10),
                  _TipBlock(
                    icon: Icons.person_outlined,
                    label: '姿势建议',
                    color: _tertiary,
                    text: spot.poseDescription!,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Shared sub-widgets ─────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;
  const _InfoCard({required this.icon, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: _primary.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: _primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 17, color: _primary),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1A1A2E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _RouteRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _RouteRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: _primary),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(fontSize: 11, color: _neutral)),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A1A2E),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TipItem extends StatelessWidget {
  final int number;
  final String text;
  const _TipItem({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [_primary, _secondary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Center(
            child: Text(
              '$number',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF3A3A5C),
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }
}

class _TipBlock extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final String text;
  const _TipBlock(
      {required this.icon,
      required this.label,
      required this.color,
      required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: color)),
                const SizedBox(height: 3),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF3A3A5C),
                    height: 1.55,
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

class _CircleBackBtn extends StatelessWidget {
  final VoidCallback onTap;
  const _CircleBackBtn({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Icon(Icons.arrow_back_ios_new_rounded,
            color: Colors.white, size: 16),
      ),
    );
  }
}

// ── SliverPersistentHeader delegate for TabBar ─────────────────────────
class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  const _TabBarDelegate({required this.child});

  @override
  double get minExtent => 44;
  @override
  double get maxExtent => 44;

  @override
  Widget build(
          BuildContext context, double shrinkOffset, bool overlapsContent) =>
      child;

  @override
  bool shouldRebuild(_TabBarDelegate oldDelegate) =>
      oldDelegate.child != child;
}
