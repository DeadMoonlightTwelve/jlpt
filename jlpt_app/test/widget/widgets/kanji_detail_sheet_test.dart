import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jlpt_app/features/kanji/widgets/kanji_detail_sheet.dart';
import 'package:jlpt_app/models/word.dart';
import 'package:jlpt_app/models/word_kanji.dart';

void main() {
  final testKanji = WordKanji(
    id: 1,
    wordId: 1,
    kanji: '食',
    kanjiMeaning: '먹을 식',
  );

  final testWords = [
    Word(id: 1, word: '食べる', reading: 'たべる', meaningKo: '먹다', jlptLevel: 5),
    Word(id: 5, word: '食事', reading: 'しょくじ', meaningKo: '식사', jlptLevel: 5),
  ];

  group('KanjiDetailSheet', () {
    testWidgets('should display kanji character large', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: KanjiDetailSheet(
              kanji: testKanji,
              relatedWords: testWords,
            ),
          ),
        ),
      );

      expect(find.text('食'), findsOneWidget);
    });

    testWidgets('should display kanji meaning', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: KanjiDetailSheet(
              kanji: testKanji,
              relatedWords: testWords,
            ),
          ),
        ),
      );

      expect(find.text('먹을 식'), findsOneWidget);
    });

    testWidgets('should display related words', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: KanjiDetailSheet(
              kanji: testKanji,
              relatedWords: testWords,
            ),
          ),
        ),
      );

      expect(find.text('食べる'), findsOneWidget);
      expect(find.text('食事'), findsOneWidget);
    });

    testWidgets('should display 관련 단어 없음 when no related words',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: KanjiDetailSheet(
              kanji: testKanji,
              relatedWords: const [],
            ),
          ),
        ),
      );

      expect(find.text('관련 단어 없음'), findsOneWidget);
    });

    testWidgets('should display divider between kanji and word list',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: KanjiDetailSheet(
              kanji: testKanji,
              relatedWords: testWords,
            ),
          ),
        ),
      );

      expect(find.byType(Divider), findsOneWidget);
    });
  });
}
