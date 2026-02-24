import 'package:equatable/equatable.dart';

class ReviewCard extends Equatable {
  final int id;
  final int wordId;
  final double easinessFactor;
  final int intervalDays;
  final int repetitions;
  final String nextReviewDate;
  final String? lastReviewDate;

  const ReviewCard({
    required this.id,
    required this.wordId,
    this.easinessFactor = 2.5,
    this.intervalDays = 0,
    this.repetitions = 0,
    required this.nextReviewDate,
    this.lastReviewDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'word_id': wordId,
      'easiness_factor': easinessFactor,
      'interval_days': intervalDays,
      'repetitions': repetitions,
      'next_review_date': nextReviewDate,
      'last_review_date': lastReviewDate,
    };
  }

  factory ReviewCard.fromMap(Map<String, dynamic> map) {
    return ReviewCard(
      id: map['id'] as int,
      wordId: map['word_id'] as int,
      easinessFactor: (map['easiness_factor'] as num).toDouble(),
      intervalDays: map['interval_days'] as int,
      repetitions: map['repetitions'] as int,
      nextReviewDate: map['next_review_date'] as String,
      lastReviewDate: map['last_review_date'] as String?,
    );
  }

  ReviewCard copyWith({
    int? id,
    int? wordId,
    double? easinessFactor,
    int? intervalDays,
    int? repetitions,
    String? nextReviewDate,
    String? lastReviewDate,
  }) {
    return ReviewCard(
      id: id ?? this.id,
      wordId: wordId ?? this.wordId,
      easinessFactor: easinessFactor ?? this.easinessFactor,
      intervalDays: intervalDays ?? this.intervalDays,
      repetitions: repetitions ?? this.repetitions,
      nextReviewDate: nextReviewDate ?? this.nextReviewDate,
      lastReviewDate: lastReviewDate ?? this.lastReviewDate,
    );
  }

  @override
  List<Object?> get props => [
        id,
        wordId,
        easinessFactor,
        intervalDays,
        repetitions,
        nextReviewDate,
        lastReviewDate,
      ];
}
