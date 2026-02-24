import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jlpt_app/features/settings/screens/settings_screen.dart';

void main() {
  group('SettingsScreen', () {
    testWidgets('should display app bar title', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: SettingsScreen(
              dailyGoal: 20,
              notificationsEnabled: true,
              notificationTimes: const ['20:00'],
              onDailyGoalChanged: (_) {},
              onNotificationsToggled: (_) {},
              onNotificationTimesChanged: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('설정'), findsOneWidget);
    });

    testWidgets('should display daily goal slider', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: SettingsScreen(
              dailyGoal: 20,
              notificationsEnabled: true,
              notificationTimes: const ['20:00'],
              onDailyGoalChanged: (_) {},
              onNotificationsToggled: (_) {},
              onNotificationTimesChanged: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('일일 새 단어 수'), findsOneWidget);
      expect(find.text('20'), findsOneWidget);
      expect(find.byType(Slider), findsOneWidget);
    });

    testWidgets('should display notification toggle', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: SettingsScreen(
              dailyGoal: 20,
              notificationsEnabled: true,
              notificationTimes: const ['20:00'],
              onDailyGoalChanged: (_) {},
              onNotificationsToggled: (_) {},
              onNotificationTimesChanged: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('학습 알림'), findsOneWidget);
      expect(find.byType(SwitchListTile), findsOneWidget);
    });

    testWidgets('should display notification time when enabled', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: SettingsScreen(
              dailyGoal: 20,
              notificationsEnabled: true,
              notificationTimes: const ['20:00'],
              onDailyGoalChanged: (_) {},
              onNotificationsToggled: (_) {},
              onNotificationTimesChanged: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('알림 시간'), findsOneWidget);
      expect(find.text('20:00'), findsOneWidget);
    });

    testWidgets('should hide notification times when disabled', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: SettingsScreen(
              dailyGoal: 20,
              notificationsEnabled: false,
              notificationTimes: const ['20:00'],
              onDailyGoalChanged: (_) {},
              onNotificationsToggled: (_) {},
              onNotificationTimesChanged: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('알림 시간'), findsNothing);
    });

    testWidgets('should call onDailyGoalChanged when slider moves',
        (tester) async {
      int? changedValue;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: SettingsScreen(
              dailyGoal: 20,
              notificationsEnabled: true,
              notificationTimes: const ['20:00'],
              onDailyGoalChanged: (v) => changedValue = v,
              onNotificationsToggled: (_) {},
              onNotificationTimesChanged: (_) {},
            ),
          ),
        ),
      );

      // Drag slider to the right
      final slider = find.byType(Slider);
      await tester.drag(slider, const Offset(100, 0));
      await tester.pumpAndSettle();

      expect(changedValue, isNotNull);
    });

    testWidgets('should call onNotificationsToggled when switch tapped',
        (tester) async {
      bool? toggledValue;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: SettingsScreen(
              dailyGoal: 20,
              notificationsEnabled: true,
              notificationTimes: const ['20:00'],
              onDailyGoalChanged: (_) {},
              onNotificationsToggled: (v) => toggledValue = v,
              onNotificationTimesChanged: (_) {},
            ),
          ),
        ),
      );

      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();

      expect(toggledValue, isFalse);
    });

    testWidgets('should display multiple notification times', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: SettingsScreen(
              dailyGoal: 20,
              notificationsEnabled: true,
              notificationTimes: const ['08:00', '12:00', '20:00'],
              onDailyGoalChanged: (_) {},
              onNotificationsToggled: (_) {},
              onNotificationTimesChanged: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('08:00'), findsOneWidget);
      expect(find.text('12:00'), findsOneWidget);
      expect(find.text('20:00'), findsOneWidget);
      expect(find.byIcon(Icons.remove_circle_outline), findsNWidgets(3));
    });

    testWidgets('should show add time button when notifications enabled',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: SettingsScreen(
              dailyGoal: 20,
              notificationsEnabled: true,
              notificationTimes: const ['20:00'],
              onDailyGoalChanged: (_) {},
              onNotificationsToggled: (_) {},
              onNotificationTimesChanged: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('알림 시간 추가'), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
    });

    testWidgets('should call onNotificationTimesChanged when remove tapped',
        (tester) async {
      List<String>? updatedTimes;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: SettingsScreen(
              dailyGoal: 20,
              notificationsEnabled: true,
              notificationTimes: const ['08:00', '20:00'],
              onDailyGoalChanged: (_) {},
              onNotificationsToggled: (_) {},
              onNotificationTimesChanged: (v) => updatedTimes = v,
            ),
          ),
        ),
      );

      // Tap the remove button for the first time entry
      final removeButtons = find.byIcon(Icons.remove_circle_outline);
      await tester.tap(removeButtons.first);
      await tester.pumpAndSettle();

      expect(updatedTimes, equals(['20:00']));
    });
  });
}
