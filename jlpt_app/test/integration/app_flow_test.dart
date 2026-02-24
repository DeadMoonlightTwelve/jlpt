import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jlpt_app/features/home/screens/home_screen.dart';
import 'package:jlpt_app/features/study/screens/study_screen.dart';
import 'package:jlpt_app/features/settings/screens/settings_screen.dart';
import 'package:jlpt_app/features/statistics/screens/statistics_screen.dart';
import 'package:jlpt_app/features/word_list/screens/word_list_screen.dart';
import 'package:jlpt_app/models/word.dart';
import 'package:jlpt_app/services/statistics_service.dart';
import 'package:jlpt_app/services/study_session_service.dart';

void main() {
  final testWords = [
    Word(id: 1, word: '食べる', reading: 'たべる', meaningKo: 'to eat', jlptLevel: 5),
    Word(id: 2, word: '飲む', reading: 'のむ', meaningKo: 'to drink', jlptLevel: 5),
    Word(id: 3, word: '行く', reading: 'いく', meaningKo: 'to go', jlptLevel: 5),
  ];

  group('App Flow Integration', () {
    testWidgets('Home → Study → complete full session flow', (tester) async {
      final evaluated = <({int wordId, StudyButton button})>[];

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: StudyScreen(
              words: testWords,
              onEvaluate: (wordId, button) {
                evaluated.add((wordId: wordId, button: button));
              },
            ),
          ),
        ),
      );

      // Card 1: 食べる
      expect(find.text('食べる'), findsOneWidget);
      expect(find.text('1 / 3'), findsOneWidget);

      // Flip card 1
      await tester.tap(find.text('食べる'));
      await tester.pumpAndSettle();

      // Evaluate card 1 as easy
      await tester.tap(find.text('쉬웠어요'));
      await tester.pumpAndSettle();

      // Card 2: 飲む
      expect(find.text('飲む'), findsOneWidget);
      expect(find.text('2 / 3'), findsOneWidget);

      // Flip card 2
      await tester.tap(find.text('飲む'));
      await tester.pumpAndSettle();

      // Evaluate card 2 as hard
      await tester.tap(find.text('어려웠어요'));
      await tester.pumpAndSettle();

      // Card 3: 行く
      expect(find.text('行く'), findsOneWidget);
      expect(find.text('3 / 3'), findsOneWidget);

      // Flip card 3
      await tester.tap(find.text('行く'));
      await tester.pumpAndSettle();

      // Evaluate card 3 as again
      await tester.tap(find.text('모르겠어요'));
      await tester.pumpAndSettle();

      // Session complete
      expect(find.text('학습 완료!'), findsOneWidget);
      expect(find.text('3개 단어를 학습했습니다'), findsOneWidget);

      // Verify all evaluations were recorded
      expect(evaluated.length, 3);
      expect(evaluated[0].wordId, 1);
      expect(evaluated[0].button, StudyButton.easy);
      expect(evaluated[1].wordId, 2);
      expect(evaluated[1].button, StudyButton.hard);
      expect(evaluated[2].wordId, 3);
      expect(evaluated[2].button, StudyButton.again);
    });

    testWidgets('Home screen displays all JLPT levels', (tester) async {
      int? tappedLevel;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: HomeScreen(onLevelTap: (level) => tappedLevel = level),
          ),
        ),
      );

      expect(find.text('JLPT 단어 학습'), findsOneWidget);

      // All 5 levels displayed
      for (final level in [5, 4, 3, 2, 1]) {
        expect(find.text('JLPT N$level'), findsOneWidget);
      }

      // Tap N5
      await tester.tap(find.text('JLPT N5'));
      await tester.pumpAndSettle();
      expect(tappedLevel, 5);
    });

    testWidgets('Word list search and filter flow', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: WordListScreen(words: testWords, level: 5),
          ),
        ),
      );

      // All words visible
      expect(find.text('食べる'), findsOneWidget);
      expect(find.text('飲む'), findsOneWidget);
      expect(find.text('行く'), findsOneWidget);

      // Open search
      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();

      // Search for 'eat'
      await tester.enterText(find.byType(TextField), 'eat');
      await tester.pumpAndSettle();

      expect(find.text('食べる'), findsOneWidget);
      expect(find.text('飲む'), findsNothing);
      expect(find.text('行く'), findsNothing);

      // Clear search
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      // All words visible again
      expect(find.text('食べる'), findsOneWidget);
      expect(find.text('飲む'), findsOneWidget);
      expect(find.text('行く'), findsOneWidget);
    });

    testWidgets('Statistics screen displays all sections', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: StatisticsScreen(
              streak: 7,
              todayCount: 15,
              dailyCounts: [
                DailyStudyCount(date: '2026-01-30', count: 10),
                DailyStudyCount(date: '2026-01-31', count: 15),
              ],
              levelProgress: [
                LevelProgress(level: 5, totalWords: 684, masteredWords: 100),
                LevelProgress(level: 4, totalWords: 640, masteredWords: 50),
              ],
            ),
          ),
        ),
      );

      expect(find.text('7'), findsOneWidget); // streak
      expect(find.text('15'), findsAtLeast(1)); // today count (also in chart)
      expect(find.text('일별 학습량'), findsOneWidget);
      expect(find.text('레벨별 진행률'), findsOneWidget);
      expect(find.text('N5'), findsOneWidget);
      expect(find.text('N4'), findsOneWidget);
    });

    testWidgets('Settings screen full interaction flow', (tester) async {
      int dailyGoal = 20;
      bool notificationsEnabled = true;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: StatefulBuilder(
              builder: (context, setState) {
                return SettingsScreen(
                  dailyGoal: dailyGoal,
                  notificationsEnabled: notificationsEnabled,
                  notificationTimes: const ['20:00'],
                  onDailyGoalChanged: (v) => setState(() => dailyGoal = v),
                  onNotificationsToggled: (v) =>
                      setState(() => notificationsEnabled = v),
                  onNotificationTimesChanged: (_) {},
                  showAds: true,
                  onRemoveAdsTap: () {},
                  onRestorePurchaseTap: () {},
                );
              },
            ),
          ),
        ),
      );

      // Settings sections visible
      expect(find.text('학습'), findsOneWidget);
      expect(find.text('알림'), findsOneWidget);
      expect(find.text('구독'), findsOneWidget);

      // Daily goal and notification controls present
      expect(find.text('일일 새 단어 수'), findsOneWidget);
      expect(find.text('학습 알림'), findsOneWidget);
      expect(find.text('알림 시간'), findsOneWidget);
      expect(find.text('광고 제거'), findsOneWidget);
      expect(find.text('구매 복원'), findsOneWidget);

      // Toggle notifications off
      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();

      // Notification time should be hidden
      expect(find.text('알림 시간'), findsNothing);
    });
  });
}
