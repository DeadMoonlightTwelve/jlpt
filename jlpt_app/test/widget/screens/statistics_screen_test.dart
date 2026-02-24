import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jlpt_app/features/statistics/screens/statistics_screen.dart';
import 'package:jlpt_app/services/statistics_service.dart';

void main() {
  group('StatisticsScreen', () {
    final sampleDailyCounts = [
      DailyStudyCount(date: '2026-01-29', count: 10),
      DailyStudyCount(date: '2026-01-30', count: 15),
      DailyStudyCount(date: '2026-01-31', count: 8),
    ];

    final sampleProgress = [
      LevelProgress(level: 5, totalWords: 684, masteredWords: 50),
      LevelProgress(level: 4, totalWords: 640, masteredWords: 30),
      LevelProgress(level: 3, totalWords: 1730, masteredWords: 10),
      LevelProgress(level: 2, totalWords: 1812, masteredWords: 0),
      LevelProgress(level: 1, totalWords: 3427, masteredWords: 0),
    ];

    testWidgets('should display streak count', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: StatisticsScreen(
              streak: 5,
              todayCount: 25,
              dailyCounts: sampleDailyCounts,
              levelProgress: sampleProgress,
            ),
          ),
        ),
      );

      expect(find.text('5'), findsOneWidget);
      expect(find.text('연속 학습일'), findsOneWidget);
    });

    testWidgets('should display today study count', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: StatisticsScreen(
              streak: 5,
              todayCount: 25,
              dailyCounts: sampleDailyCounts,
              levelProgress: sampleProgress,
            ),
          ),
        ),
      );

      expect(find.text('25'), findsOneWidget);
      expect(find.text('오늘 학습'), findsOneWidget);
    });

    testWidgets('should display level progress section', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: StatisticsScreen(
              streak: 0,
              todayCount: 0,
              dailyCounts: const [],
              levelProgress: sampleProgress,
            ),
          ),
        ),
      );

      expect(find.text('레벨별 진행률'), findsOneWidget);
      expect(find.text('N5'), findsOneWidget);
      expect(find.text('N1'), findsOneWidget);
    });

    testWidgets('should display empty state when no data', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: StatisticsScreen(
              streak: 0,
              todayCount: 0,
              dailyCounts: const [],
              levelProgress: const [],
            ),
          ),
        ),
      );

      expect(find.text('0'), findsWidgets);
    });

    testWidgets('should display app bar title', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: StatisticsScreen(
              streak: 0,
              todayCount: 0,
              dailyCounts: const [],
              levelProgress: const [],
            ),
          ),
        ),
      );

      expect(find.text('학습 통계'), findsOneWidget);
    });
  });
}
