import 'package:jlpt_app/core/algorithms/sm2_algorithm.dart';
import 'package:jlpt_app/models/review_card.dart';
import 'package:jlpt_app/models/word.dart';
import 'package:jlpt_app/repositories/review_repository.dart';
import 'package:jlpt_app/repositories/word_repository.dart';

enum StudyButton { again, hard, easy }

class StudyQueueItem {
  final Word word;
  final ReviewCard? existingCard;

  const StudyQueueItem({required this.word, this.existingCard});
}

class StudyQueue {
  final List<StudyQueueItem> reviewItems;
  final List<Word> newItems;

  const StudyQueue({required this.reviewItems, required this.newItems});

  int get totalCount => reviewItems.length + newItems.length;
}

class StudySessionService {
  final WordRepository wordRepository;
  final ReviewRepository reviewRepository;

  StudySessionService({
    required this.wordRepository,
    required this.reviewRepository,
  });

  static int qualityFromButton(StudyButton button) {
    switch (button) {
      case StudyButton.again:
        return 1;
      case StudyButton.hard:
        return 3;
      case StudyButton.easy:
        return 5;
    }
  }

  Future<StudyQueue> buildStudyQueue({
    required int jlptLevel,
    required String today,
    required int newWordsPerDay,
  }) async {
    final dueCards = await reviewRepository.getDueCards(today);

    final reviewItems = <StudyQueueItem>[];
    for (final card in dueCards) {
      final word = await wordRepository.getWordById(card.wordId);
      if (word != null && word.jlptLevel == jlptLevel) {
        reviewItems.add(StudyQueueItem(word: word, existingCard: card));
      }
    }

    final newWords = await reviewRepository.getNewWordsForLevel(
      jlptLevel,
      newWordsPerDay,
    );

    return StudyQueue(reviewItems: reviewItems, newItems: newWords);
  }

  Future<SM2Result> processAnswer({
    required int wordId,
    required int quality,
    required String today,
  }) async {
    final existingCard = await reviewRepository.getCardByWordId(wordId);
    final todayDate = DateTime.parse(today);

    if (existingCard != null) {
      final result = SM2Algorithm.calculate(
        quality: quality,
        currentEF: existingCard.easinessFactor,
        currentInterval: existingCard.intervalDays,
        currentRepetitions: existingCard.repetitions,
        today: todayDate,
      );

      final updatedCard = existingCard.copyWith(
        easinessFactor: result.easinessFactor,
        intervalDays: result.intervalDays,
        repetitions: result.repetitions,
        nextReviewDate: result.nextReviewDate,
        lastReviewDate: today,
      );

      await reviewRepository.updateCard(updatedCard);
      await reviewRepository.logStudy(
        wordId: wordId,
        quality: quality,
        studiedAt: today,
      );
      return result;
    } else {
      final result = SM2Algorithm.calculate(
        quality: quality,
        currentEF: 2.5,
        currentInterval: 0,
        currentRepetitions: 0,
        today: todayDate,
      );

      final newCard = ReviewCard(
        id: 0,
        wordId: wordId,
        easinessFactor: result.easinessFactor,
        intervalDays: result.intervalDays,
        repetitions: result.repetitions,
        nextReviewDate: result.nextReviewDate,
        lastReviewDate: today,
      );

      await reviewRepository.createCard(newCard);
      await reviewRepository.logStudy(
        wordId: wordId,
        quality: quality,
        studiedAt: today,
      );
      return result;
    }
  }
}
