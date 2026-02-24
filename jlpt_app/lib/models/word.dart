import 'package:equatable/equatable.dart';

class Word extends Equatable {
  final int id;
  final String word;
  final String reading;
  final String meaningKo;
  final int jlptLevel;

  Word({
    required this.id,
    required this.word,
    required this.reading,
    required this.meaningKo,
    required this.jlptLevel,
  }) {
    if (jlptLevel < 1 || jlptLevel > 5) {
      throw ArgumentError('jlptLevel must be between 1 and 5, got $jlptLevel');
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'word': word,
      'reading': reading,
      'meaning_ko': meaningKo,
      'jlpt_level': jlptLevel,
    };
  }

  factory Word.fromMap(Map<String, dynamic> map) {
    return Word(
      id: map['id'] as int,
      word: map['word'] as String,
      reading: map['reading'] as String,
      meaningKo: map['meaning_ko'] as String,
      jlptLevel: map['jlpt_level'] as int,
    );
  }

  @override
  List<Object?> get props => [id, word, reading, meaningKo, jlptLevel];
}
