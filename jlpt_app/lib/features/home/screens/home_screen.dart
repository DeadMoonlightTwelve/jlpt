import 'package:flutter/material.dart';
import 'package:jlpt_app/services/statistics_service.dart';

class HomeScreen extends StatelessWidget {
  final void Function(int level)? onLevelTap;
  final List<LevelProgress> levelProgress;
  final int? lastStudiedLevel;

  const HomeScreen({
    super.key,
    this.onLevelTap,
    this.levelProgress = const [],
    this.lastStudiedLevel,
  });

  static const _levels = [5, 4, 3, 2, 1];

  static const _levelColors = {
    5: Colors.green,
    4: Colors.teal,
    3: Colors.blue,
    2: Colors.orange,
    1: Colors.red,
  };

  static const _levelDescriptions = {
    5: '기초',
    4: '초급',
    3: '중급',
    2: '중상급',
    1: '상급',
  };

  @override
  Widget build(BuildContext context) {
    final progressMap = {for (final p in levelProgress) p.level: p};

    return Scaffold(
      appBar: AppBar(
        title: const Text('JLPT 단어 학습'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView.separated(
          itemCount: _levels.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final level = _levels[index];
            return _LevelCard(
              level: level,
              color: _levelColors[level]!,
              description: _levelDescriptions[level]!,
              progress: progressMap[level],
              isRecentlyStudied: lastStudiedLevel == level,
              onTap: () => onLevelTap?.call(level),
            );
          },
        ),
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  final int level;
  final Color color;
  final String description;
  final LevelProgress? progress;
  final bool isRecentlyStudied;
  final VoidCallback onTap;

  const _LevelCard({
    required this.level,
    required this.color,
    required this.description,
    required this.onTap,
    this.progress,
    this.isRecentlyStudied = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  'N$level',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'JLPT N$level',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (isRecentlyStudied) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '최근 학습',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: color,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    if (progress != null) ...[
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: progress!.progressRatio,
                        backgroundColor: Colors.grey[200],
                        color: color,
                        minHeight: 4,
                        borderRadius: BorderRadius.circular(2),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${progress!.masteredWords} / ${progress!.totalWords} 단어 마스터',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }
}
