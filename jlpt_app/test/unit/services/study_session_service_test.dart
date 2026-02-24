import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:jlpt_app/models/word.dart';
import 'package:jlpt_app/models/review_card.dart';
import 'package:jlpt_app/repositories/word_repository.dart';
import 'package:jlpt_app/repositories/review_repository.dart';
import 'package:jlpt_app/services/study_session_service.dart';

class MockWordRepository extends Mock implements WordRepository {}

class MockReviewRepository extends Mock implements ReviewRepository {}

void main() {
  late MockWordRepository mockWordRepo;
  late MockReviewRepository mockReviewRepo;
  late StudySessionService service;

  setUp(() {
    mockWordRepo = MockWordRepository();
    mockReviewRepo = MockReviewRepository();
    service = StudySessionService(
      wordRepository: mockWordRepo,
      reviewRepository: mockReviewRepo,
    );
  });

  setUpAll(() {
    registerFallbackValue(ReviewCard(
      id: 0,
      wordId: 0,
      nextReviewDate: '2026-01-31',
    ));
  });

  group('StudySessionService', () {
    final sampleWords = [
      Word(id: 1, word: '食べる', reading: 'たべる', meaningKo: 'to eat', jlptLevel: 5),
      Word(id: 2, word: '飲む', reading: 'のむ', meaningKo: 'to drink', jlptLevel: 5),
      Word(id: 3, word: '行く', reading: 'いく', meaningKo: 'to go', jlptLevel: 5),
      Word(id: 4, word: '来る', reading: 'くる', meaningKo: 'to come', jlptLevel: 5),
      Word(id: 5, word: '見る', reading: 'みる', meaningKo: 'to see', jlptLevel: 5),
    ];

    final dueCards = [
      ReviewCard(
        id: 1,
        wordId: 1,
        easinessFactor: 2.5,
        intervalDays: 1,
        repetitions: 1,
        nextReviewDate: '2026-01-31',
        lastReviewDate: '2026-01-30',
      ),
      ReviewCard(
        id: 2,
        wordId: 2,
        easinessFactor: 2.3,
        intervalDays: 1,
        repetitions: 0,
        nextReviewDate: '2026-01-31',
        lastReviewDate: '2026-01-30',
      ),
    ];

    group('buildStudyQueue', () {
      test('should include due review cards in queue', () async {
        when(() => mockReviewRepo.getDueCards('2026-01-31'))
            .thenAnswer((_) async => dueCards);
        when(() => mockWordRepo.getWordById(1))
            .thenAnswer((_) async => sampleWords[0]);
        when(() => mockWordRepo.getWordById(2))
            .thenAnswer((_) async => sampleWords[1]);
        when(() => mockReviewRepo.getNewWordsForLevel(5, any()))
            .thenAnswer((_) async => []);

        final queue = await service.buildStudyQueue(
          jlptLevel: 5,
          today: '2026-01-31',
          newWordsPerDay: 5,
        );

        expect(queue.reviewItems.length, 2);
        expect(queue.reviewItems[0].word.word, '食べる');
      });

      test('should include new words up to daily limit', () async {
        when(() => mockReviewRepo.getDueCards('2026-01-31'))
            .thenAnswer((_) async => []);
        when(() => mockReviewRepo.getNewWordsForLevel(5, 3))
            .thenAnswer((_) async => [sampleWords[2], sampleWords[3], sampleWords[4]]);

        final queue = await service.buildStudyQueue(
          jlptLevel: 5,
          today: '2026-01-31',
          newWordsPerDay: 3,
        );

        expect(queue.newItems.length, 3);
        expect(queue.newItems[0].word, '行く');
      });

      test('should combine review and new items in queue', () async {
        when(() => mockReviewRepo.getDueCards('2026-01-31'))
            .thenAnswer((_) async => dueCards);
        when(() => mockWordRepo.getWordById(1))
            .thenAnswer((_) async => sampleWords[0]);
        when(() => mockWordRepo.getWordById(2))
            .thenAnswer((_) async => sampleWords[1]);
        when(() => mockReviewRepo.getNewWordsForLevel(5, 3))
            .thenAnswer((_) async => [sampleWords[2], sampleWords[3], sampleWords[4]]);

        final queue = await service.buildStudyQueue(
          jlptLevel: 5,
          today: '2026-01-31',
          newWordsPerDay: 3,
        );

        expect(queue.totalCount, 5);
        expect(queue.reviewItems.length, 2);
        expect(queue.newItems.length, 3);
      });

      test('should return empty queue when no cards due and no new words', () async {
        when(() => mockReviewRepo.getDueCards('2026-01-31'))
            .thenAnswer((_) async => []);
        when(() => mockReviewRepo.getNewWordsForLevel(5, 5))
            .thenAnswer((_) async => []);

        final queue = await service.buildStudyQueue(
          jlptLevel: 5,
          today: '2026-01-31',
          newWordsPerDay: 5,
        );

        expect(queue.totalCount, 0);
      });
    });

    group('processAnswer', () {
      test('should update review card with SM-2 result for existing card', () async {
        final existingCard = ReviewCard(
          id: 1,
          wordId: 1,
          easinessFactor: 2.5,
          intervalDays: 1,
          repetitions: 1,
          nextReviewDate: '2026-01-31',
          lastReviewDate: '2026-01-30',
        );

        when(() => mockReviewRepo.getCardByWordId(1))
            .thenAnswer((_) async => existingCard);
        when(() => mockReviewRepo.updateCard(any()))
            .thenAnswer((_) async {});
        when(() => mockReviewRepo.logStudy(
              wordId: any(named: 'wordId'),
              quality: any(named: 'quality'),
              studiedAt: any(named: 'studiedAt'),
            )).thenAnswer((_) async {});

        final result = await service.processAnswer(
          wordId: 1,
          quality: 5,
          today: '2026-01-31',
        );

        expect(result.intervalDays, 6);
        expect(result.repetitions, 2);
        verify(() => mockReviewRepo.updateCard(any())).called(1);
        verify(() => mockReviewRepo.logStudy(
              wordId: 1,
              quality: 5,
              studiedAt: '2026-01-31',
            )).called(1);
      });

      test('should create new review card for first-time word', () async {
        when(() => mockReviewRepo.getCardByWordId(3))
            .thenAnswer((_) async => null);
        when(() => mockReviewRepo.createCard(any()))
            .thenAnswer((_) async => 5);
        when(() => mockReviewRepo.logStudy(
              wordId: any(named: 'wordId'),
              quality: any(named: 'quality'),
              studiedAt: any(named: 'studiedAt'),
            )).thenAnswer((_) async {});

        final result = await service.processAnswer(
          wordId: 3,
          quality: 5,
          today: '2026-01-31',
        );

        expect(result.intervalDays, 1);
        expect(result.repetitions, 1);
        verify(() => mockReviewRepo.createCard(any())).called(1);
        verify(() => mockReviewRepo.logStudy(
              wordId: 3,
              quality: 5,
              studiedAt: '2026-01-31',
            )).called(1);
      });

      test('should handle failed answer (quality < 3)', () async {
        final existingCard = ReviewCard(
          id: 1,
          wordId: 1,
          easinessFactor: 2.5,
          intervalDays: 6,
          repetitions: 2,
          nextReviewDate: '2026-01-31',
          lastReviewDate: '2026-01-25',
        );

        when(() => mockReviewRepo.getCardByWordId(1))
            .thenAnswer((_) async => existingCard);
        when(() => mockReviewRepo.updateCard(any()))
            .thenAnswer((_) async {});
        when(() => mockReviewRepo.logStudy(
              wordId: any(named: 'wordId'),
              quality: any(named: 'quality'),
              studiedAt: any(named: 'studiedAt'),
            )).thenAnswer((_) async {});

        final result = await service.processAnswer(
          wordId: 1,
          quality: 1,
          today: '2026-01-31',
        );

        expect(result.intervalDays, 1);
        expect(result.repetitions, 0);
      });
    });

    group('quality mapping', () {
      test('should map button labels to quality values', () {
        expect(StudySessionService.qualityFromButton(StudyButton.again), 1);
        expect(StudySessionService.qualityFromButton(StudyButton.hard), 3);
        expect(StudySessionService.qualityFromButton(StudyButton.easy), 5);
      });
    });
  });
}
