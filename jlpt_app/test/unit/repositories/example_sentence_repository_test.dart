import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite/sqflite.dart';
import 'package:jlpt_app/repositories/example_sentence_repository.dart';

class MockDatabase extends Mock implements Database {}

void main() {
  late MockDatabase mockDb;
  late ExampleSentenceRepository repository;

  setUp(() {
    mockDb = MockDatabase();
    repository = ExampleSentenceRepository(mockDb);
  });

  group('ExampleSentenceRepository', () {
    group('getSentencesForWord', () {
      test('should return sentences for a given word id', () async {
        when(() => mockDb.rawQuery(
              'SELECT es.* FROM example_sentences es '
              'JOIN sentence_words sw ON es.id = sw.sentence_id '
              'WHERE sw.word_id = ?',
              [1],
            )).thenAnswer((_) async => [
              {
                'id': 1,
                'japanese': '食べ物が好きです。',
                'reading': 'たべものがすきです。',
                'meaning_en': 'I like food.',
                'jlpt_level_max': 5,
              },
              {
                'id': 2,
                'japanese': '何を食べますか？',
                'reading': 'なにをたべますか？',
                'meaning_en': 'What do you eat?',
                'jlpt_level_max': 5,
              },
            ]);

        final sentences = await repository.getSentencesForWord(1);

        expect(sentences.length, 2);
        expect(sentences[0].japanese, '食べ物が好きです。');
        expect(sentences[1].japanese, '何を食べますか？');
      });

      test('should return empty list when no sentences found', () async {
        when(() => mockDb.rawQuery(
              'SELECT es.* FROM example_sentences es '
              'JOIN sentence_words sw ON es.id = sw.sentence_id '
              'WHERE sw.word_id = ?',
              [999],
            )).thenAnswer((_) async => []);

        final sentences = await repository.getSentencesForWord(999);

        expect(sentences, isEmpty);
      });
    });

    group('getSentencesByLevel', () {
      test('should return sentences for a given JLPT level', () async {
        when(() => mockDb.rawQuery(
              'SELECT * FROM example_sentences WHERE jlpt_level_max = ? LIMIT ?',
              [5, 5],
            )).thenAnswer((_) async => [
              {
                'id': 1,
                'japanese': '食べ物が好きです。',
                'reading': 'たべものがすきです。',
                'meaning_en': 'I like food.',
                'jlpt_level_max': 5,
              },
            ]);

        final sentences = await repository.getSentencesByLevel(5);

        expect(sentences.length, 1);
        expect(sentences[0].jlptLevelMax, 5);
      });

      test('should respect custom limit', () async {
        when(() => mockDb.rawQuery(
              'SELECT * FROM example_sentences WHERE jlpt_level_max = ? LIMIT ?',
              [5, 2],
            )).thenAnswer((_) async => [
              {
                'id': 1,
                'japanese': '食べ物が好きです。',
                'reading': null,
                'meaning_en': 'I like food.',
                'jlpt_level_max': 5,
              },
              {
                'id': 2,
                'japanese': '水を飲みます。',
                'reading': null,
                'meaning_en': 'I drink water.',
                'jlpt_level_max': 5,
              },
            ]);

        final sentences =
            await repository.getSentencesByLevel(5, limit: 2);

        expect(sentences.length, 2);
      });
    });
  });
}
