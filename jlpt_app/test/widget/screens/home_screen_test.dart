import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jlpt_app/features/home/screens/home_screen.dart';
import 'package:jlpt_app/services/statistics_service.dart';

void main() {
  group('HomeScreen', () {
    testWidgets('should display all 5 JLPT level cards', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: HomeScreen()),
        ),
      );

      expect(find.text('N5'), findsOneWidget);
      expect(find.text('N4'), findsOneWidget);
      expect(find.text('N3'), findsOneWidget);
      expect(find.text('N2'), findsOneWidget);
      expect(find.text('N1'), findsOneWidget);
    });

    testWidgets('should display app title', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: HomeScreen()),
        ),
      );

      expect(find.text('JLPT 단어 학습'), findsOneWidget);
    });

    testWidgets('level cards should be tappable', (tester) async {
      var tappedLevel = 0;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: HomeScreen(
              onLevelTap: (level) => tappedLevel = level,
            ),
          ),
        ),
      );

      await tester.tap(find.text('N5'));
      expect(tappedLevel, 5);
    });

    testWidgets('should show progress bars when levelProgress is provided',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: HomeScreen(
              levelProgress: const [
                LevelProgress(level: 5, totalWords: 100, masteredWords: 40),
                LevelProgress(level: 4, totalWords: 200, masteredWords: 0),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(LinearProgressIndicator), findsWidgets);
      expect(find.text('40 / 100 단어 마스터'), findsOneWidget);
      expect(find.text('0 / 200 단어 마스터'), findsOneWidget);
    });

    testWidgets('should show no progress bars when levelProgress is empty',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: HomeScreen()),
        ),
      );

      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets('should show 최근 학습 badge on lastStudiedLevel card',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: HomeScreen(
              lastStudiedLevel: 3,
            ),
          ),
        ),
      );

      expect(find.text('최근 학습'), findsOneWidget);
    });

    testWidgets('should not show 최근 학습 badge when lastStudiedLevel is null',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: HomeScreen()),
        ),
      );

      expect(find.text('최근 학습'), findsNothing);
    });
  });
}
