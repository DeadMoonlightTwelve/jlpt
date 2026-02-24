import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite/sqflite.dart';
import 'package:jlpt_app/services/statistics_service.dart';

class MockDatabase extends Mock implements Database {}

void main() {
  late MockDatabase mockDb;
  late StatisticsService service;

  setUp(() {
    mockDb = MockDatabase();
    service = StatisticsService(mockDb);
  });

  group('StatisticsService', () {
    group('getDailyStudyCounts', () {
      test('should return study counts per day for last 7 days', () async {
        when(() => mockDb.rawQuery(any(), any()))
            .thenAnswer((_) async => [
              {'date': '2026-01-25', 'count': 10},
              {'date': '2026-01-26', 'count': 15},
              {'date': '2026-01-27', 'count': 0},
              {'date': '2026-01-28', 'count': 20},
              {'date': '2026-01-29', 'count': 5},
              {'date': '2026-01-30', 'count': 12},
              {'date': '2026-01-31', 'count': 8},
            ]);

        final counts = await service.getDailyStudyCounts(
          today: '2026-01-31',
          days: 7,
        );

        expect(counts.length, 7);
        expect(counts.first.date, '2026-01-25');
        expect(counts.first.count, 10);
        expect(counts.last.date, '2026-01-31');
        expect(counts.last.count, 8);
      });
    });

    group('getStreak', () {
      test('should return consecutive study days including today', () async {
        when(() => mockDb.rawQuery(any(), any()))
            .thenAnswer((_) async => [
              {'date': '2026-01-31'},
              {'date': '2026-01-30'},
              {'date': '2026-01-29'},
            ]);

        final streak = await service.getStreak(today: '2026-01-31');

        expect(streak, 3);
      });

      test('should return 0 when no study today', () async {
        when(() => mockDb.rawQuery(any(), any()))
            .thenAnswer((_) async => [
              {'date': '2026-01-30'},
              {'date': '2026-01-29'},
            ]);

        final streak = await service.getStreak(today: '2026-01-31');

        expect(streak, 0);
      });

      test('should return 1 when only studied today', () async {
        when(() => mockDb.rawQuery(any(), any()))
            .thenAnswer((_) async => [
              {'date': '2026-01-31'},
            ]);

        final streak = await service.getStreak(today: '2026-01-31');

        expect(streak, 1);
      });

      test('should break streak on gap day', () async {
        when(() => mockDb.rawQuery(any(), any()))
            .thenAnswer((_) async => [
              {'date': '2026-01-31'},
              {'date': '2026-01-30'},
              // gap on 01-29
              {'date': '2026-01-28'},
            ]);

        final streak = await service.getStreak(today: '2026-01-31');

        expect(streak, 2);
      });
    });

    group('getMasteredCountByLevel', () {
      test('should return count of mastered words (interval >= 21 days)', () async {
        when(() => mockDb.rawQuery(any(), any()))
            .thenAnswer((_) async => [
              {'count': 45},
            ]);

        final count = await service.getMasteredCountByLevel(5);

        expect(count, 45);
      });
    });

    group('getLevelProgress', () {
      test('should return progress for all levels', () async {
        // Total words per level
        when(() => mockDb.rawQuery(
              'SELECT COUNT(*) as count FROM words WHERE jlpt_level = ?',
              [5],
            )).thenAnswer((_) async => [{'count': 684}]);
        when(() => mockDb.rawQuery(
              'SELECT COUNT(*) as count FROM words WHERE jlpt_level = ?',
              [4],
            )).thenAnswer((_) async => [{'count': 640}]);
        when(() => mockDb.rawQuery(
              'SELECT COUNT(*) as count FROM words WHERE jlpt_level = ?',
              [3],
            )).thenAnswer((_) async => [{'count': 1730}]);
        when(() => mockDb.rawQuery(
              'SELECT COUNT(*) as count FROM words WHERE jlpt_level = ?',
              [2],
            )).thenAnswer((_) async => [{'count': 1812}]);
        when(() => mockDb.rawQuery(
              'SELECT COUNT(*) as count FROM words WHERE jlpt_level = ?',
              [1],
            )).thenAnswer((_) async => [{'count': 3427}]);

        // Mastered per level
        for (final level in [5, 4, 3, 2, 1]) {
          when(() => mockDb.rawQuery(
                'SELECT COUNT(*) as count FROM review_cards rc '
                'JOIN words w ON rc.word_id = w.id '
                'WHERE w.jlpt_level = ? AND rc.interval_days >= 21',
                [level],
              )).thenAnswer((_) async => [{'count': level * 10}]);
        }

        final progress = await service.getLevelProgress();

        expect(progress.length, 5);
        expect(progress[0].level, 5);
        expect(progress[0].totalWords, 684);
        expect(progress[0].masteredWords, 50);
      });
    });

    group('getTodayStudyCount', () {
      test('should return number of words studied today', () async {
        when(() => mockDb.rawQuery(any(), any()))
            .thenAnswer((_) async => [
              {'count': 25},
            ]);

        final count = await service.getTodayStudyCount(today: '2026-01-31');

        expect(count, 25);
      });
    });

    group('getLastStudiedLevel', () {
      test('should return level of most recently studied word', () async {
        when(() => mockDb.rawQuery(
              'SELECT w.jlpt_level FROM study_log sl '
              'JOIN words w ON sl.word_id = w.id '
              'ORDER BY sl.studied_at DESC LIMIT 1',
            )).thenAnswer((_) async => [
              {'jlpt_level': 3},
            ]);

        final level = await service.getLastStudiedLevel();

        expect(level, 3);
      });

      test('should return null when no study history exists', () async {
        when(() => mockDb.rawQuery(
              'SELECT w.jlpt_level FROM study_log sl '
              'JOIN words w ON sl.word_id = w.id '
              'ORDER BY sl.studied_at DESC LIMIT 1',
            )).thenAnswer((_) async => []);

        final level = await service.getLastStudiedLevel();

        expect(level, isNull);
      });
    });
  });
}
