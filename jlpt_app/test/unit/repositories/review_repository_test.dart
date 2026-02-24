import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite/sqflite.dart';
import 'package:jlpt_app/models/review_card.dart';
import 'package:jlpt_app/repositories/review_repository.dart';

class MockDatabase extends Mock implements Database {}

void main() {
  late MockDatabase mockDb;
  late ReviewRepository repository;

  setUp(() {
    mockDb = MockDatabase();
    repository = ReviewRepository(mockDb);
  });

  group('ReviewRepository', () {
    group('getDueCards', () {
      test('should return cards due for review today', () async {
        when(() => mockDb.query(
              'review_cards',
              where: 'next_review_date <= ?',
              whereArgs: ['2026-01-31'],
            )).thenAnswer((_) async => [
              {
                'id': 1,
                'word_id': 10,
                'easiness_factor': 2.5,
                'interval_days': 1,
                'repetitions': 1,
                'next_review_date': '2026-01-31',
                'last_review_date': '2026-01-30',
              },
            ]);

        final cards = await repository.getDueCards('2026-01-31');

        expect(cards.length, 1);
        expect(cards[0].wordId, 10);
      });

      test('should return empty list when no cards are due', () async {
        when(() => mockDb.query(
              'review_cards',
              where: 'next_review_date <= ?',
              whereArgs: ['2026-01-31'],
            )).thenAnswer((_) async => []);

        final cards = await repository.getDueCards('2026-01-31');

        expect(cards, isEmpty);
      });
    });

    group('getCardByWordId', () {
      test('should return card for a specific word', () async {
        when(() => mockDb.query(
              'review_cards',
              where: 'word_id = ?',
              whereArgs: [10],
            )).thenAnswer((_) async => [
              {
                'id': 1,
                'word_id': 10,
                'easiness_factor': 2.5,
                'interval_days': 0,
                'repetitions': 0,
                'next_review_date': '2026-01-31',
                'last_review_date': null,
              },
            ]);

        final card = await repository.getCardByWordId(10);

        expect(card, isNotNull);
        expect(card!.wordId, 10);
      });

      test('should return null when no card exists for word', () async {
        when(() => mockDb.query(
              'review_cards',
              where: 'word_id = ?',
              whereArgs: [999],
            )).thenAnswer((_) async => []);

        final card = await repository.getCardByWordId(999);

        expect(card, isNull);
      });
    });

    group('createCard', () {
      test('should insert a new review card', () async {
        final card = ReviewCard(
          id: 0,
          wordId: 10,
          nextReviewDate: '2026-01-31',
        );

        when(() => mockDb.insert('review_cards', any()))
            .thenAnswer((_) async => 1);

        final id = await repository.createCard(card);

        expect(id, 1);
        verify(() => mockDb.insert('review_cards', any())).called(1);
      });
    });

    group('updateCard', () {
      test('should update an existing review card', () async {
        final card = ReviewCard(
          id: 1,
          wordId: 10,
          easinessFactor: 2.36,
          intervalDays: 6,
          repetitions: 2,
          nextReviewDate: '2026-02-06',
          lastReviewDate: '2026-01-31',
        );

        when(() => mockDb.update(
              'review_cards',
              any(),
              where: 'id = ?',
              whereArgs: [1],
            )).thenAnswer((_) async => 1);

        await repository.updateCard(card);

        verify(() => mockDb.update(
              'review_cards',
              any(),
              where: 'id = ?',
              whereArgs: [1],
            )).called(1);
      });
    });

    group('getLearnedCountByLevel', () {
      test('should return count of words with review cards for a level', () async {
        when(() => mockDb.rawQuery(
              'SELECT COUNT(*) as count FROM review_cards rc '
              'JOIN words w ON rc.word_id = w.id '
              'WHERE w.jlpt_level = ?',
              [5],
            )).thenAnswer((_) async => [
              {'count': 120},
            ]);

        final count = await repository.getLearnedCountByLevel(5);

        expect(count, 120);
      });
    });

    group('getDueCountByLevel', () {
      test('should return count of due cards for a level', () async {
        when(() => mockDb.rawQuery(
              'SELECT COUNT(*) as count FROM review_cards rc '
              'JOIN words w ON rc.word_id = w.id '
              'WHERE w.jlpt_level = ? AND rc.next_review_date <= ?',
              [5, '2026-01-31'],
            )).thenAnswer((_) async => [
              {'count': 15},
            ]);

        final count = await repository.getDueCountByLevel(5, '2026-01-31');

        expect(count, 15);
      });
    });

    group('logStudy', () {
      test('should insert a study log entry', () async {
        when(() => mockDb.insert('study_log', any()))
            .thenAnswer((_) async => 1);

        await repository.logStudy(
          wordId: 10,
          quality: 5,
          studiedAt: '2026-01-31',
        );

        verify(() => mockDb.insert('study_log', {
              'word_id': 10,
              'quality': 5,
              'studied_at': '2026-01-31',
            })).called(1);
      });
    });
  });
}
