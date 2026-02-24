import 'package:flutter/material.dart';
import 'package:jlpt_app/services/statistics_service.dart';

class StatisticsScreen extends StatelessWidget {
  final int streak;
  final int todayCount;
  final List<DailyStudyCount> dailyCounts;
  final List<LevelProgress> levelProgress;

  const StatisticsScreen({
    super.key,
    required this.streak,
    required this.todayCount,
    required this.dailyCounts,
    required this.levelProgress,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('학습 통계')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary cards
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    value: '$streak',
                    label: '연속 학습일',
                    icon: Icons.local_fire_department,
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    value: '$todayCount',
                    label: '오늘 학습',
                    icon: Icons.school,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Daily chart
            if (dailyCounts.isNotEmpty) ...[
              const Text(
                '일별 학습량',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 120,
                child: _DailyBarChart(counts: dailyCounts),
              ),
              const SizedBox(height: 24),
            ],

            // Level progress
            if (levelProgress.isNotEmpty) ...[
              const Text(
                '레벨별 진행률',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...levelProgress.map((lp) => _LevelProgressTile(progress: lp)),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}

class _DailyBarChart extends StatelessWidget {
  final List<DailyStudyCount> counts;

  const _DailyBarChart({required this.counts});

  @override
  Widget build(BuildContext context) {
    final maxCount = counts.fold<int>(
        1, (max, c) => c.count > max ? c.count : max);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: counts.map((c) {
        final height = maxCount > 0 ? (c.count / maxCount) * 80 : 0.0;
        final dayLabel = c.date.substring(8); // DD part

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '${c.count}',
                  style: const TextStyle(fontSize: 10),
                ),
                const SizedBox(height: 4),
                Container(
                  height: height,
                  decoration: BoxDecoration(
                    color: Colors.indigo.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  dayLabel,
                  style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _LevelProgressTile extends StatelessWidget {
  final LevelProgress progress;

  const _LevelProgressTile({required this.progress});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'N${progress.level}',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              Text(
                '${progress.masteredWords} / ${progress.totalWords}',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: progress.progressRatio,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }
}
