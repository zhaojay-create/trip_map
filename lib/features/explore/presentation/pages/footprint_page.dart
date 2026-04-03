import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/footprint.dart';
import '../../domain/repositories/guide_repository.dart';

class FootprintPage extends StatelessWidget {
  const FootprintPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('我的足迹')),
      body: FutureBuilder<List<Footprint>>(
        future: GetIt.I<GuideRepository>().getFootprints(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('加载失败: ${snapshot.error}'));
          }
          final footprints = snapshot.data ?? [];
          if (footprints.isEmpty) {
            return const Center(child: Text('还没有足迹'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: footprints.length,
            itemBuilder: (context, index) => _FootprintCard(footprint: footprints[index]),
          );
        },
      ),
    );
  }
}

class _FootprintCard extends StatelessWidget {
  final Footprint footprint;
  const _FootprintCard({required this.footprint});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.place, color: AppTheme.accentColor),
                const SizedBox(width: 8),
                Text(footprint.city,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const Spacer(),
                Text('${footprint.travelDate.year}.${footprint.travelDate.month}',
                    style: const TextStyle(color: AppTheme.textSecondary)),
              ],
            ),
            if (footprint.sourceGuideName != null) ...[
              const SizedBox(height: 4),
              Text('来自攻略: ${footprint.sourceGuideName}',
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
            ],
            if (footprint.stops.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: footprint.stops
                    .map((s) => Chip(
                          label: Text(s.name, style: const TextStyle(fontSize: 12)),
                          avatar: const Icon(Icons.location_on, size: 14),
                          visualDensity: VisualDensity.compact,
                        ))
                    .toList(),
              ),
            ],
            if (footprint.summary != null) ...[
              const SizedBox(height: 8),
              Text(footprint.summary!, style: const TextStyle(fontSize: 14)),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.photo, size: 14, color: AppTheme.textSecondary),
                const SizedBox(width: 4),
                Text('${footprint.photos.length}张照片',
                    style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                const Spacer(),
                Text('总花费 ¥${footprint.totalExpense.toStringAsFixed(0)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
