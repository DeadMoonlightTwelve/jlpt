import 'package:flutter_test/flutter_test.dart';
import 'package:jlpt_app/models/review_card.dart';

void main() {
  group('ReviewCard', () {
    test('should create a ReviewCard with default values', () {
      final card = ReviewCard(
        id: 1,
        wordId: 10,
        nextReviewDate: '2026-01-31',
      );

      expect(card.id, 1);
      expect(card.wordId, 10);
      expect(card.easinessFactor, 2.5);
      expect(card.intervalDays, 0);
      expect(card.repetitions, 0);
      expect(card.nextReviewDate, '2026-01-31');
      expect(card.lastReviewDate, isNull);
    });

    test('should create a ReviewCard with custom values', () {
      final card = ReviewCard(
        id: 1,
        wordId: 10,
        easinessFactor: 2.1,
        intervalDays: 6,
        repetitions: 2,
        nextReviewDate: '2026-02-06',
        lastReviewDate: '2026-01-31',
      );

      expect(card.easinessFactor, 2.1);
      expect(card.intervalDays, 6);
      expect(card.repetitions, 2);
      expect(card.lastReviewDate, '2026-01-31');
    });

    test('should convert ReviewCard to Map', () {
      final card = ReviewCard(
        id: 1,
        wordId: 10,
        easinessFactor: 2.5,
        intervalDays: 1,
        repetitions: 1,
        nextReviewDate: '2026-02-01',
        lastReviewDate: '2026-01-31',
      );

      final map = card.toMap();

      expect(map['id'], 1);
      expect(map['word_id'], 10);
      expect(map['easiness_factor'], 2.5);
      expect(map['interval_days'], 1);
      expect(map['repetitions'], 1);
      expect(map['next_review_date'], '2026-02-01');
      expect(map['last_review_date'], '2026-01-31');
    });

    test('should create ReviewCard from Map', () {
      final map = {
        'id': 1,
        'word_id': 10,
        'easiness_factor': 2.5,
        'interval_days': 6,
        'repetitions': 2,
        'next_review_date': '2026-02-06',
        'last_review_date': '2026-01-31',
      };

      final card = ReviewCard.fromMap(map);

      expect(card.id, 1);
      expect(card.wordId, 10);
      expect(card.easinessFactor, 2.5);
      expect(card.intervalDays, 6);
      expect(card.repetitions, 2);
      expect(card.nextReviewDate, '2026-02-06');
      expect(card.lastReviewDate, '2026-01-31');
    });

    test('should create ReviewCard from Map with null lastReviewDate', () {
      final map = {
        'id': 1,
        'word_id': 10,
        'easiness_factor': 2.5,
        'interval_days': 0,
        'repetitions': 0,
        'next_review_date': '2026-01-31',
        'last_review_date': null,
      };

      final card = ReviewCard.fromMap(map);

      expect(card.lastReviewDate, isNull);
    });

    test('should support equality comparison', () {
      final card1 = ReviewCard(
        id: 1,
        wordId: 10,
        nextReviewDate: '2026-01-31',
      );
      final card2 = ReviewCard(
        id: 1,
        wordId: 10,
        nextReviewDate: '2026-01-31',
      );

      expect(card1, equals(card2));
    });

    test('should create a copy with updated fields via copyWith', () {
      final card = ReviewCard(
        id: 1,
        wordId: 10,
        nextReviewDate: '2026-01-31',
      );

      final updated = card.copyWith(
        easinessFactor: 2.1,
        intervalDays: 6,
        repetitions: 2,
        nextReviewDate: '2026-02-06',
        lastReviewDate: '2026-01-31',
      );

      expect(updated.id, 1);
      expect(updated.wordId, 10);
      expect(updated.easinessFactor, 2.1);
      expect(updated.intervalDays, 6);
      expect(updated.repetitions, 2);
      expect(updated.nextReviewDate, '2026-02-06');
      expect(updated.lastReviewDate, '2026-01-31');
    });
  });
}
