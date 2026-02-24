import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jlpt_app/features/word_list/screens/word_list_screen.dart';
import 'package:jlpt_app/models/word.dart';

void main() {
  final testWords = [
    Word(id: 1, word: '食べる', reading: 'たべる', meaningKo: 'to eat', jlptLevel: 5),
    Word(id: 2, word: '飲む', reading: 'のむ', meaningKo: 'to drink', jlptLevel: 5),
    Word(id: 3, word: '行く', reading: 'いく', meaningKo: 'to go', jlptLevel: 5),
    Word(id: 4, word: 'すごい', reading: 'すごい', meaningKo: 'amazing', jlptLevel: 5),
  ];

  group('WordListScreen', () {
    testWidgets('should display all words in list', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: WordListScreen(words: testWords, level: 5),
          ),
        ),
      );

      expect(find.text('食べる'), findsOneWidget);
      expect(find.text('飲む'), findsOneWidget);
      expect(find.text('行く'), findsOneWidget);
      expect(find.text('すごい'), findsOneWidget);
    });

    testWidgets('should display reading and meaning for each word',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: WordListScreen(words: testWords, level: 5),
          ),
        ),
      );

      // Reading and meaning are combined in subtitle
      expect(find.textContaining('たべる'), findsOneWidget);
      expect(find.textContaining('to eat'), findsOneWidget);
    });

    testWidgets('should display level in app bar', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: WordListScreen(words: testWords, level: 5),
          ),
        ),
      );

      expect(find.text('N5 단어 목록'), findsOneWidget);
    });

    testWidgets('should filter words by search query', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: WordListScreen(words: testWords, level: 5),
          ),
        ),
      );

      // Tap search icon
      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();

      // Type search query
      await tester.enterText(find.byType(TextField), '食');
      await tester.pumpAndSettle();

      expect(find.text('食べる'), findsOneWidget);
      expect(find.text('飲む'), findsNothing);
    });

    testWidgets('should filter by Korean meaning', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: WordListScreen(words: testWords, level: 5),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'drink');
      await tester.pumpAndSettle();

      expect(find.text('飲む'), findsOneWidget);
      expect(find.text('食べる'), findsNothing);
    });

    testWidgets('should show empty state when no search results',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: WordListScreen(words: testWords, level: 5),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'zzzzz');
      await tester.pumpAndSettle();

      expect(find.text('검색 결과가 없습니다'), findsOneWidget);
    });
  });
}
