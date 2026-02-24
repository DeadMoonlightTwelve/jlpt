import 'dart:math';

class SM2Result {
  final double easinessFactor;
  final int intervalDays;
  final int repetitions;
  final String nextReviewDate;

  const SM2Result({
    required this.easinessFactor,
    required this.intervalDays,
    required this.repetitions,
    required this.nextReviewDate,
  });
}

class SM2Algorithm {
  static const double _minEF = 1.3;

  static SM2Result calculate({
    required int quality,
    required double currentEF,
    required int currentInterval,
    required int currentRepetitions,
    DateTime? today,
  }) {
    if (quality < 0 || quality > 5) {
      throw ArgumentError('quality must be between 0 and 5, got $quality');
    }

    final now = today ?? DateTime.now();
    int interval;
    int repetitions;

    if (quality >= 3) {
      if (currentRepetitions == 0) {
        interval = 1;
      } else if (currentRepetitions == 1) {
        interval = 6;
      } else {
        interval = (currentInterval * currentEF).round();
      }
      repetitions = currentRepetitions + 1;
    } else {
      interval = 1;
      repetitions = 0;
    }

    final newEF = max(
      _minEF,
      currentEF +
          (0.1 -
              (5 - quality) * (0.08 + (5 - quality) * 0.02)),
    );

    final nextDate = now.add(Duration(days: interval));
    final nextReviewDate =
        '${nextDate.year}-${nextDate.month.toString().padLeft(2, '0')}-${nextDate.day.toString().padLeft(2, '0')}';

    return SM2Result(
      easinessFactor: newEF,
      intervalDays: interval,
      repetitions: repetitions,
      nextReviewDate: nextReviewDate,
    );
  }
}
