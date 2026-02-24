import 'package:flutter_test/flutter_test.dart';
import 'package:jlpt_app/models/example_sentence.dart';

void main() {
  group('ExampleSentence', () {
    const testSentence = ExampleSentence(
      id: 1,
      japanese: '食べ物が好きです。',
      reading: 'たべものがすきです。',
      meaningEn: 'I like food.',
      jlptLevelMax: 5,
    );

    group('fromMap', () {
      test('should create from map with all fields', () {
        final map = {
          'id': 1,
          'japanese': '食べ物が好きです。',
          'reading': 'たべものがすきです。',
          'meaning_en': 'I like food.',
          'jlpt_level_max': 5,
        };

        final sentence = ExampleSentence.fromMap(map);

        expect(sentence.id, 1);
        expect(sentence.japanese, '食べ物が好きです。');
        expect(sentence.reading, 'たべものがすきです。');
        expect(sentence.meaningEn, 'I like food.');
        expect(sentence.jlptLevelMax, 5);
      });

      test('should create from map with null reading', () {
        final map = {
          'id': 2,
          'japanese': 'すごいです。',
          'reading': null,
          'meaning_en': 'It is amazing.',
          'jlpt_level_max': 5,
        };

        final sentence = ExampleSentence.fromMap(map);

        expect(sentence.reading, isNull);
      });
    });

    group('toMap', () {
      test('should convert to map with correct keys', () {
        final map = testSentence.toMap();

        expect(map['id'], 1);
        expect(map['japanese'], '食べ物が好きです。');
        expect(map['reading'], 'たべものがすきです。');
        expect(map['meaning_en'], 'I like food.');
        expect(map['jlpt_level_max'], 5);
      });
    });

    group('equality', () {
      test('two sentences with same fields should be equal', () {
        const other = ExampleSentence(
          id: 1,
          japanese: '食べ物が好きです。',
          reading: 'たべものがすきです。',
          meaningEn: 'I like food.',
          jlptLevelMax: 5,
        );

        expect(testSentence, equals(other));
      });

      test('sentences with different ids should not be equal', () {
        const other = ExampleSentence(
          id: 99,
          japanese: '食べ物が好きです。',
          reading: 'たべものがすきです。',
          meaningEn: 'I like food.',
          jlptLevelMax: 5,
        );

        expect(testSentence, isNot(equals(other)));
      });
    });
  });
}
