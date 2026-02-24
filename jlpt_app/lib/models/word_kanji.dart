import 'package:equatable/equatable.dart';

class WordKanji extends Equatable {
  final int id;
  final int wordId;
  final String kanji;
  final String kanjiMeaning;

  const WordKanji({
    required this.id,
    required this.wordId,
    required this.kanji,
    required this.kanjiMeaning,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'word_id': wordId,
      'kanji': kanji,
      'kanji_meaning': kanjiMeaning,
    };
  }

  factory WordKanji.fromMap(Map<String, dynamic> map) {
    return WordKanji(
      id: map['id'] as int,
      wordId: map['word_id'] as int,
      kanji: map['kanji'] as String,
      kanjiMeaning: map['kanji_meaning'] as String,
    );
  }

  @override
  List<Object?> get props => [id, wordId, kanji, kanjiMeaning];
}
