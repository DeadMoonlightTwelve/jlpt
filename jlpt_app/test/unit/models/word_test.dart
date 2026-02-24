import 'package:flutter_test/flutter_test.dart';
import 'package:jlpt_app/models/word.dart';
import 'package:jlpt_app/models/word_kanji.dart';

void main() {
  group('Word', () {
    test('should create a Word with all required fields', () {
      final word = Word(
        id: 1,
        word: '食べる',
        reading: 'たべる',
        meaningKo: '먹다',
        jlptLevel: 5,
      );

      expect(word.id, 1);
      expect(word.word, '食べる');
      expect(word.reading, 'たべる');
      expect(word.meaningKo, '먹다');
      expect(word.jlptLevel, 5);
    });

    test('should convert Word to Map', () {
      final word = Word(
        id: 1,
        word: '食べる',
        reading: 'たべる',
        meaningKo: '먹다',
        jlptLevel: 5,
      );

      final map = word.toMap();

      expect(map['id'], 1);
      expect(map['word'], '食べる');
      expect(map['reading'], 'たべる');
      expect(map['meaning_ko'], '먹다');
      expect(map['jlpt_level'], 5);
    });

    test('should create Word from Map', () {
      final map = {
        'id': 1,
        'word': '飲む',
        'reading': 'のむ',
        'meaning_ko': '마시다',
        'jlpt_level': 5,
      };

      final word = Word.fromMap(map);

      expect(word.id, 1);
      expect(word.word, '飲む');
      expect(word.reading, 'のむ');
      expect(word.meaningKo, '마시다');
      expect(word.jlptLevel, 5);
    });

    test('should support equality comparison', () {
      final word1 = Word(
        id: 1,
        word: '食べる',
        reading: 'たべる',
        meaningKo: '먹다',
        jlptLevel: 5,
      );
      final word2 = Word(
        id: 1,
        word: '食べる',
        reading: 'たべる',
        meaningKo: '먹다',
        jlptLevel: 5,
      );

      expect(word1, equals(word2));
    });

    test('jlptLevel should be between 1 and 5', () {
      expect(
        () => Word(
          id: 1,
          word: 'test',
          reading: 'test',
          meaningKo: 'test',
          jlptLevel: 0,
        ),
        throwsA(isA<ArgumentError>()),
      );

      expect(
        () => Word(
          id: 1,
          word: 'test',
          reading: 'test',
          meaningKo: 'test',
          jlptLevel: 6,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });
  });

  group('WordKanji', () {
    test('should create a WordKanji with all required fields', () {
      final kanji = WordKanji(
        id: 1,
        wordId: 1,
        kanji: '食',
        kanjiMeaning: '먹을 식',
      );

      expect(kanji.id, 1);
      expect(kanji.wordId, 1);
      expect(kanji.kanji, '食');
      expect(kanji.kanjiMeaning, '먹을 식');
    });

    test('should convert WordKanji to Map', () {
      final kanji = WordKanji(
        id: 1,
        wordId: 1,
        kanji: '食',
        kanjiMeaning: '먹을 식',
      );

      final map = kanji.toMap();

      expect(map['id'], 1);
      expect(map['word_id'], 1);
      expect(map['kanji'], '食');
      expect(map['kanji_meaning'], '먹을 식');
    });

    test('should create WordKanji from Map', () {
      final map = {
        'id': 1,
        'word_id': 1,
        'kanji': '飲',
        'kanji_meaning': '마실 음',
      };

      final kanji = WordKanji.fromMap(map);

      expect(kanji.id, 1);
      expect(kanji.wordId, 1);
      expect(kanji.kanji, '飲');
      expect(kanji.kanjiMeaning, '마실 음');
    });
  });
}
