import 'package:flutter_test/flutter_test.dart';
import 'package:jlpt_app/core/algorithms/sm2_algorithm.dart';

void main() {
  group('SM2Algorithm', () {
    group('first review', () {
      test('quality >= 3 on first review should set interval to 1', () {
        final result = SM2Algorithm.calculate(
          quality: 4,
          currentEF: 2.5,
          currentInterval: 0,
          currentRepetitions: 0,
        );

        expect(result.intervalDays, 1);
        expect(result.repetitions, 1);
      });

      test('quality < 3 on first review should set interval to 1 and reset repetitions', () {
        final result = SM2Algorithm.calculate(
          quality: 1,
          currentEF: 2.5,
          currentInterval: 0,
          currentRepetitions: 0,
        );

        expect(result.intervalDays, 1);
        expect(result.repetitions, 0);
      });
    });

    group('second review', () {
      test('quality >= 3 on second review should set interval to 6', () {
        final result = SM2Algorithm.calculate(
          quality: 4,
          currentEF: 2.5,
          currentInterval: 1,
          currentRepetitions: 1,
        );

        expect(result.intervalDays, 6);
        expect(result.repetitions, 2);
      });
    });

    group('subsequent reviews', () {
      test('quality >= 3 on third+ review should multiply interval by EF', () {
        final result = SM2Algorithm.calculate(
          quality: 4,
          currentEF: 2.5,
          currentInterval: 6,
          currentRepetitions: 2,
        );

        // 6 * 2.5 = 15
        expect(result.intervalDays, 15);
        expect(result.repetitions, 3);
      });

      test('quality >= 3 on fourth review should continue multiplying', () {
        final result = SM2Algorithm.calculate(
          quality: 5,
          currentEF: 2.8,
          currentInterval: 16,
          currentRepetitions: 3,
        );

        // round(16 * 2.8) = 45
        expect(result.intervalDays, 45);
        expect(result.repetitions, 4);
      });
    });

    group('failed review (quality < 3)', () {
      test('should reset repetitions and interval to 1', () {
        final result = SM2Algorithm.calculate(
          quality: 2,
          currentEF: 2.5,
          currentInterval: 15,
          currentRepetitions: 3,
        );

        expect(result.intervalDays, 1);
        expect(result.repetitions, 0);
      });

      test('quality = 0 should reset and decrease EF', () {
        final result = SM2Algorithm.calculate(
          quality: 0,
          currentEF: 2.5,
          currentInterval: 6,
          currentRepetitions: 2,
        );

        expect(result.intervalDays, 1);
        expect(result.repetitions, 0);
        // EF = 2.5 + (0.1 - 5*(0.08 + 5*0.02)) = 2.5 + (0.1 - 0.9) = 1.7
        expect(result.easinessFactor, closeTo(1.7, 0.01));
      });
    });

    group('easiness factor', () {
      test('quality = 5 should increase EF', () {
        final result = SM2Algorithm.calculate(
          quality: 5,
          currentEF: 2.5,
          currentInterval: 1,
          currentRepetitions: 1,
        );

        // EF = 2.5 + (0.1 - 0*(0.08 + 0*0.02)) = 2.5 + 0.1 = 2.6
        expect(result.easinessFactor, closeTo(2.6, 0.01));
      });

      test('quality = 3 should decrease EF', () {
        final result = SM2Algorithm.calculate(
          quality: 3,
          currentEF: 2.5,
          currentInterval: 1,
          currentRepetitions: 1,
        );

        // EF = 2.5 + (0.1 - 2*(0.08 + 2*0.02)) = 2.5 + (0.1 - 0.24) = 2.36
        expect(result.easinessFactor, closeTo(2.36, 0.01));
      });

      test('EF should never go below 1.3', () {
        final result = SM2Algorithm.calculate(
          quality: 0,
          currentEF: 1.3,
          currentInterval: 1,
          currentRepetitions: 0,
        );

        expect(result.easinessFactor, 1.3);
      });

      test('multiple failures should not push EF below 1.3', () {
        var ef = 1.5;
        for (var i = 0; i < 10; i++) {
          final result = SM2Algorithm.calculate(
            quality: 0,
            currentEF: ef,
            currentInterval: 1,
            currentRepetitions: 0,
          );
          ef = result.easinessFactor;
        }

        expect(ef, greaterThanOrEqualTo(1.3));
      });
    });

    group('next review date', () {
      test('should calculate next review date from today', () {
        final today = DateTime(2026, 1, 31);
        final result = SM2Algorithm.calculate(
          quality: 4,
          currentEF: 2.5,
          currentInterval: 0,
          currentRepetitions: 0,
          today: today,
        );

        expect(result.nextReviewDate, '2026-02-01'); // today + 1 day
      });

      test('should calculate correct date for 6-day interval', () {
        final today = DateTime(2026, 1, 31);
        final result = SM2Algorithm.calculate(
          quality: 4,
          currentEF: 2.5,
          currentInterval: 1,
          currentRepetitions: 1,
          today: today,
        );

        expect(result.nextReviewDate, '2026-02-06'); // today + 6 days
      });
    });

    group('quality validation', () {
      test('should throw for quality < 0', () {
        expect(
          () => SM2Algorithm.calculate(
            quality: -1,
            currentEF: 2.5,
            currentInterval: 0,
            currentRepetitions: 0,
          ),
          throwsA(isA<ArgumentError>()),
        );
      });

      test('should throw for quality > 5', () {
        expect(
          () => SM2Algorithm.calculate(
            quality: 6,
            currentEF: 2.5,
            currentInterval: 0,
            currentRepetitions: 0,
          ),
          throwsA(isA<ArgumentError>()),
        );
      });
    });

    group('full learning sequence simulation', () {
      test('should produce expected intervals for consecutive quality=5', () {
        var ef = 2.5;
        var interval = 0;
        var reps = 0;
        final expectedIntervals = [1, 6, 16, 45, 131];

        for (final expected in expectedIntervals) {
          final result = SM2Algorithm.calculate(
            quality: 5,
            currentEF: ef,
            currentInterval: interval,
            currentRepetitions: reps,
          );
          expect(result.intervalDays, expected,
              reason: 'After ${reps + 1} reviews');
          ef = result.easinessFactor;
          interval = result.intervalDays;
          reps = result.repetitions;
        }
      });
    });
  });
}
