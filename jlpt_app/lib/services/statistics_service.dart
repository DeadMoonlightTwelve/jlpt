import 'package:sqflite/sqflite.dart';

class DailyStudyCount {
  final String date;
  final int count;

  const DailyStudyCount({required this.date, required this.count});
}

class LevelProgress {
  final int level;
  final int totalWords;
  final int masteredWords;

  const LevelProgress({
    required this.level,
    required this.totalWords,
    required this.masteredWords,
  });

  double get progressRatio =>
      totalWords == 0 ? 0.0 : masteredWords / totalWords;
}

class StatisticsService {
  final Database _db;

  StatisticsService(this._db);

  Future<List<DailyStudyCount>> getDailyStudyCounts({
    required String today,
    required int days,
  }) async {
    final todayDate = DateTime.parse(today);
    final startDate = todayDate.subtract(Duration(days: days - 1));
    final startStr =
        '${startDate.year}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}';

    final results = await _db.rawQuery(
      'SELECT DATE(studied_at) as date, COUNT(*) as count '
      'FROM study_log '
      'WHERE DATE(studied_at) >= ? AND DATE(studied_at) <= ? '
      'GROUP BY DATE(studied_at) '
      'ORDER BY date',
      [startStr, today],
    );

    // Fill in missing dates with 0
    final counts = <DailyStudyCount>[];
    final resultMap = {
      for (final r in results) r['date'] as String: r['count'] as int
    };

    for (var i = 0; i < days; i++) {
      final d = startDate.add(Duration(days: i));
      final dateStr =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      counts.add(DailyStudyCount(
        date: dateStr,
        count: resultMap[dateStr] ?? 0,
      ));
    }

    return counts;
  }

  Future<int> getStreak({required String today}) async {
    final results = await _db.rawQuery(
      'SELECT DISTINCT DATE(studied_at) as date '
      'FROM study_log '
      'WHERE DATE(studied_at) <= ? '
      'ORDER BY date DESC',
      [today],
    );

    if (results.isEmpty) return 0;

    final dates = results.map((r) => r['date'] as String).toList();

    // First date must be today
    if (dates[0] != today) return 0;

    var streak = 1;
    var currentDate = DateTime.parse(today);

    for (var i = 1; i < dates.length; i++) {
      final expectedPrev = currentDate.subtract(const Duration(days: 1));
      final expectedStr =
          '${expectedPrev.year}-${expectedPrev.month.toString().padLeft(2, '0')}-${expectedPrev.day.toString().padLeft(2, '0')}';

      if (dates[i] == expectedStr) {
        streak++;
        currentDate = expectedPrev;
      } else {
        break;
      }
    }

    return streak;
  }

  Future<int> getMasteredCountByLevel(int jlptLevel) async {
    final results = await _db.rawQuery(
      'SELECT COUNT(*) as count FROM review_cards rc '
      'JOIN words w ON rc.word_id = w.id '
      'WHERE w.jlpt_level = ? AND rc.interval_days >= 21',
      [jlptLevel],
    );
    return results.first['count'] as int;
  }

  Future<List<LevelProgress>> getLevelProgress() async {
    final progress = <LevelProgress>[];

    for (final level in [5, 4, 3, 2, 1]) {
      final totalResult = await _db.rawQuery(
        'SELECT COUNT(*) as count FROM words WHERE jlpt_level = ?',
        [level],
      );
      final total = totalResult.first['count'] as int;

      final masteredResult = await _db.rawQuery(
        'SELECT COUNT(*) as count FROM review_cards rc '
        'JOIN words w ON rc.word_id = w.id '
        'WHERE w.jlpt_level = ? AND rc.interval_days >= 21',
        [level],
      );
      final mastered = masteredResult.first['count'] as int;

      progress.add(LevelProgress(
        level: level,
        totalWords: total,
        masteredWords: mastered,
      ));
    }

    return progress;
  }

  Future<int> getTodayStudyCount({required String today}) async {
    final results = await _db.rawQuery(
      'SELECT COUNT(*) as count FROM study_log '
      'WHERE DATE(studied_at) = ?',
      [today],
    );
    return results.first['count'] as int;
  }

  Future<int?> getLastStudiedLevel() async {
    final results = await _db.rawQuery(
      'SELECT w.jlpt_level FROM study_log sl '
      'JOIN words w ON sl.word_id = w.id '
      'ORDER BY sl.studied_at DESC LIMIT 1',
    );
    if (results.isEmpty) return null;
    return results.first['jlpt_level'] as int;
  }
}
