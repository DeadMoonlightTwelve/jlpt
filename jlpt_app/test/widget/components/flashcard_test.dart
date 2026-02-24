import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jlpt_app/features/study/widgets/flashcard_widget.dart';
import 'package:jlpt_app/models/word.dart';
import 'package:jlpt_app/models/word_kanji.dart';
import 'package:jlpt_app/models/example_sentence.dart';

void main() {
  final testWord = Word(
    id: 1,
    word: '食べる',
    reading: 'たべる',
    meaningKo: 'to eat',
    jlptLevel: 5,
  );

  final testKanji = [
    WordKanji(id: 1, wordId: 1, kanji: '食', kanjiMeaning: 'eat 식'),
  ];

  group('FlashcardWidget', () {
    testWidgets('should show word on front side', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FlashcardWidget(
              word: testWord,
              kanjiList: testKanji,
              isFlipped: false,
              onFlip: () {},
            ),
          ),
        ),
      );

      expect(find.text('食べる'), findsOneWidget);
      // Back side content should not be visible when not flipped
      expect(find.text('たべる'), findsNothing);
      expect(find.text('to eat'), findsNothing);
    });

    testWidgets('should show reading, meaning, and kanji on back side',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FlashcardWidget(
              word: testWord,
              kanjiList: testKanji,
              isFlipped: true,
              onFlip: () {},
            ),
          ),
        ),
      );

      expect(find.text('食べる'), findsOneWidget);
      expect(find.text('たべる'), findsOneWidget);
      expect(find.text('to eat'), findsOneWidget);
      expect(find.text('食'), findsOneWidget);
      expect(find.text('eat 식'), findsOneWidget);
    });

    testWidgets('should call onFlip when tapped', (tester) async {
      var flipped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FlashcardWidget(
              word: testWord,
              kanjiList: testKanji,
              isFlipped: false,
              onFlip: () => flipped = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(FlashcardWidget));
      expect(flipped, isTrue);
    });

    testWidgets('should display without kanji when list is empty',
        (tester) async {
      final kanaWord = Word(
        id: 2,
        word: 'すごい',
        reading: 'すごい',
        meaningKo: 'amazing',
        jlptLevel: 5,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FlashcardWidget(
              word: kanaWord,
              kanjiList: const [],
              isFlipped: true,
              onFlip: () {},
            ),
          ),
        ),
      );

      expect(find.text('すごい'), findsWidgets);
      expect(find.text('amazing'), findsOneWidget);
    });

    testWidgets('should call onKanjiTap when kanji row is tapped',
        (tester) async {
      WordKanji? tappedKanji;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FlashcardWidget(
              word: testWord,
              kanjiList: testKanji,
              isFlipped: true,
              onFlip: () {},
              onKanjiTap: (k) => tappedKanji = k,
            ),
          ),
        ),
      );

      await tester.tap(find.text('食'));
      await tester.pumpAndSettle();

      expect(tappedKanji, isNotNull);
      expect(tappedKanji!.kanji, '食');
    });

    testWidgets('should show example sentences section on back when provided',
        (tester) async {
      const sentences = [
        ExampleSentence(
          id: 1,
          japanese: '食べ物が好きです。',
          reading: 'たべものがすきです。',
          meaningEn: 'I like food.',
          jlptLevelMax: 5,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FlashcardWidget(
              word: testWord,
              kanjiList: testKanji,
              isFlipped: true,
              onFlip: () {},
              sentences: sentences,
            ),
          ),
        ),
      );

      expect(find.text('예문'), findsOneWidget);
      expect(find.text('食べ物が好きです。'), findsOneWidget);
      expect(find.text('たべものがすきです。'), findsOneWidget);
      expect(find.text('I like food.'), findsOneWidget);
    });

    testWidgets('should not show example sentences section when empty',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FlashcardWidget(
              word: testWord,
              kanjiList: testKanji,
              isFlipped: true,
              onFlip: () {},
            ),
          ),
        ),
      );

      expect(find.text('예문'), findsNothing);
    });

    testWidgets('should show at most 2 example sentences', (tester) async {
      const sentences = [
        ExampleSentence(
          id: 1,
          japanese: '食べ物が好きです。',
          reading: null,
          meaningEn: 'I like food.',
          jlptLevelMax: 5,
        ),
        ExampleSentence(
          id: 2,
          japanese: '何を食べますか？',
          reading: null,
          meaningEn: 'What do you eat?',
          jlptLevelMax: 5,
        ),
        ExampleSentence(
          id: 3,
          japanese: '毎日食べます。',
          reading: null,
          meaningEn: 'I eat every day.',
          jlptLevelMax: 5,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: FlashcardWidget(
                word: testWord,
                kanjiList: const [],
                isFlipped: true,
                onFlip: () {},
                sentences: sentences,
              ),
            ),
          ),
        ),
      );

      expect(find.text('食べ物が好きです。'), findsOneWidget);
      expect(find.text('何を食べますか？'), findsOneWidget);
      expect(find.text('毎日食べます。'), findsNothing);
    });
  });
}
