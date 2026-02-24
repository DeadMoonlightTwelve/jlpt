import 'package:equatable/equatable.dart';

class ExampleSentence extends Equatable {
  final int id;
  final String japanese;
  final String? reading;
  final String meaningEn;
  final int jlptLevelMax;

  const ExampleSentence({
    required this.id,
    required this.japanese,
    this.reading,
    required this.meaningEn,
    required this.jlptLevelMax,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'japanese': japanese,
      'reading': reading,
      'meaning_en': meaningEn,
      'jlpt_level_max': jlptLevelMax,
    };
  }

  factory ExampleSentence.fromMap(Map<String, dynamic> map) {
    return ExampleSentence(
      id: map['id'] as int,
      japanese: map['japanese'] as String,
      reading: map['reading'] as String?,
      meaningEn: map['meaning_en'] as String,
      jlptLevelMax: map['jlpt_level_max'] as int,
    );
  }

  @override
  List<Object?> get props => [id, japanese, reading, meaningEn, jlptLevelMax];
}
