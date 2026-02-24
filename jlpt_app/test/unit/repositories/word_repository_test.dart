import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite/sqflite.dart';
import 'package:jlpt_app/repositories/word_repository.dart';

class MockDatabase extends Mock implements Database {}

void main() {
  late MockDatabase mockDb;
  late WordRepository repository;

  setUp(() {
    mockDb = MockDatabase();
    repository = WordRepository(mockDb);
  });

  group('WordRepository', () {
    group('getWordsByLevel', () {
      test('should return words for a given JLPT level', () async {
        when(() => mockDb.query(
              'words',
              where: 'jlpt_level = ?',
              whereArgs: [5],
            )).thenAnswer((_) async => [
              {
                'id': 1,
                'word': '食べる',
                'reading': 'たべる',
                'meaning_ko': '먹다',
                'jlpt_level': 5,
              },
              {
                'id': 2,
                'word': '飲む',
                'reading': 'のむ',
                'meaning_ko': '마시다',
                'jlpt_level': 5,
              },
            ]);

        final words = await repository.getWordsByLevel(5);

        expect(words.length, 2);
        expect(words[0].word, '食べる');
        expect(words[1].word, '飲む');
      });

      test('should return empty list when no words exist for level', () async {
        when(() => mockDb.query(
              'words',
              where: 'jlpt_level = ?',
              whereArgs: [1],
            )).thenAnswer((_) async => []);

        final words = await repository.getWordsByLevel(1);

        expect(words, isEmpty);
      });
    });

    group('searchWords', () {
      test('should search words by Japanese keyword', () async {
        when(() => mockDb.query(
              'words',
              where: 'word LIKE ? OR reading LIKE ? OR meaning_ko LIKE ?',
              whereArgs: ['%食%', '%食%', '%食%'],
            )).thenAnswer((_) async => [
              {
                'id': 1,
                'word': '食べる',
                'reading': 'たべる',
                'meaning_ko': '먹다',
                'jlpt_level': 5,
              },
            ]);

        final words = await repository.searchWords('食');

        expect(words.length, 1);
        expect(words[0].word, '食べる');
      });

      test('should search words by Korean meaning', () async {
        when(() => mockDb.query(
              'words',
              where: 'word LIKE ? OR reading LIKE ? OR meaning_ko LIKE ?',
              whereArgs: ['%먹%', '%먹%', '%먹%'],
            )).thenAnswer((_) async => [
              {
                'id': 1,
                'word': '食べる',
                'reading': 'たべる',
                'meaning_ko': '먹다',
                'jlpt_level': 5,
              },
            ]);

        final words = await repository.searchWords('먹');

        expect(words.length, 1);
        expect(words[0].meaningKo, '먹다');
      });
    });

    group('getKanjiForWord', () {
      test('should return kanji list for a word', () async {
        when(() => mockDb.query(
              'word_kanji',
              where: 'word_id = ?',
              whereArgs: [1],
            )).thenAnswer((_) async => [
              {
                'id': 1,
                'word_id': 1,
                'kanji': '食',
                'kanji_meaning': '먹을 식',
              },
            ]);

        final kanjiList = await repository.getKanjiForWord(1);

        expect(kanjiList.length, 1);
        expect(kanjiList[0].kanji, '食');
        expect(kanjiList[0].kanjiMeaning, '먹을 식');
      });

      test('should return empty list for word without kanji', () async {
        when(() => mockDb.query(
              'word_kanji',
              where: 'word_id = ?',
              whereArgs: [99],
            )).thenAnswer((_) async => []);

        final kanjiList = await repository.getKanjiForWord(99);

        expect(kanjiList, isEmpty);
      });
    });

    group('getWordCount', () {
      test('should return total word count for a level', () async {
        when(() => mockDb.rawQuery(
              'SELECT COUNT(*) as count FROM words WHERE jlpt_level = ?',
              [5],
            )).thenAnswer((_) async => [
              {'count': 650},
            ]);

        final count = await repository.getWordCount(5);

        expect(count, 650);
      });
    });

    group('getWordById', () {
      test('should return a word by id', () async {
        when(() => mockDb.query(
              'words',
              where: 'id = ?',
              whereArgs: [1],
            )).thenAnswer((_) async => [
              {
                'id': 1,
                'word': '食べる',
                'reading': 'たべる',
                'meaning_ko': '먹다',
                'jlpt_level': 5,
              },
            ]);

        final word = await repository.getWordById(1);

        expect(word, isNotNull);
        expect(word!.word, '食べる');
      });

      test('should return null when word not found', () async {
        when(() => mockDb.query(
              'words',
              where: 'id = ?',
              whereArgs: [999],
            )).thenAnswer((_) async => []);

        final word = await repository.getWordById(999);

        expect(word, isNull);
      });
    });

    group('getWordsByKanji', () {
      test('should return words containing the given kanji', () async {
        when(() => mockDb.rawQuery(
              'SELECT w.* FROM words w '
              'JOIN word_kanji wk ON w.id = wk.word_id '
              'WHERE wk.kanji = ?',
              ['食'],
            )).thenAnswer((_) async => [
              {
                'id': 1,
                'word': '食べる',
                'reading': 'たべる',
                'meaning_ko': '먹다',
                'jlpt_level': 5,
              },
              {
                'id': 5,
                'word': '食事',
                'reading': 'しょくじ',
                'meaning_ko': '식사',
                'jlpt_level': 5,
              },
            ]);

        final words = await repository.getWordsByKanji('食');

        expect(words.length, 2);
        expect(words[0].word, '食べる');
        expect(words[1].word, '食事');
      });

      test('should return empty list when no words contain the kanji',
          () async {
        when(() => mockDb.rawQuery(
              'SELECT w.* FROM words w '
              'JOIN word_kanji wk ON w.id = wk.word_id '
              'WHERE wk.kanji = ?',
              ['龍'],
            )).thenAnswer((_) async => []);

        final words = await repository.getWordsByKanji('龍');

        expect(words, isEmpty);
      });
    });
  });
}
