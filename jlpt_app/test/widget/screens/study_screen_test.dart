import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jlpt_app/features/study/screens/study_screen.dart';
import 'package:jlpt_app/models/word.dart';

void main() {
  final testWords = [
    Word(id: 1, word: '食べる', reading: 'たべる', meaningKo: 'to eat', jlptLevel: 5),
    Word(id: 2, word: '飲む', reading: 'のむ', meaningKo: 'to drink', jlptLevel: 5),
  ];

  group('StudyScreen', () {
    testWidgets('should display first word on card front', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: StudyScreen(words: testWords),
          ),
        ),
      );

      expect(find.text('食べる'), findsOneWidget);
    });

    testWidgets('should show progress indicator', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: StudyScreen(words: testWords),
          ),
        ),
      );

      expect(find.text('1 / 2'), findsOneWidget);
    });

    testWidgets('should show "카드를 탭하세요" hint when not flipped',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: StudyScreen(words: testWords),
          ),
        ),
      );

      expect(find.text('카드를 탭하세요'), findsOneWidget);
    });

    testWidgets('should show evaluation buttons after flip', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: StudyScreen(words: testWords),
          ),
        ),
      );

      // Tap card to flip
      await tester.tap(find.text('食べる'));
      await tester.pumpAndSettle();

      expect(find.text('모르겠어요'), findsOneWidget);
      expect(find.text('어려웠어요'), findsOneWidget);
      expect(find.text('쉬웠어요'), findsOneWidget);
    });

    testWidgets('should advance to next card after evaluation', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: StudyScreen(words: testWords),
          ),
        ),
      );

      // Flip first card
      await tester.tap(find.text('食べる'));
      await tester.pumpAndSettle();

      // Evaluate as easy
      await tester.tap(find.text('쉬웠어요'));
      await tester.pumpAndSettle();

      // Should show second word
      expect(find.text('飲む'), findsOneWidget);
      expect(find.text('2 / 2'), findsOneWidget);
    });

    testWidgets('should show completion screen after all cards', (tester) async {
      final singleWord = [testWords[0]];

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: StudyScreen(words: singleWord),
          ),
        ),
      );

      // Flip and evaluate
      await tester.tap(find.text('食べる'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('쉬웠어요'));
      await tester.pumpAndSettle();

      // Should show completion
      expect(find.text('학습 완료!'), findsOneWidget);
    });

    testWidgets('should not show evaluation buttons before flip',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: StudyScreen(words: testWords),
          ),
        ),
      );

      expect(find.text('모르겠어요'), findsNothing);
      expect(find.text('어려웠어요'), findsNothing);
      expect(find.text('쉬웠어요'), findsNothing);
    });
  });
}
