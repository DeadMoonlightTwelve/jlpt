import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jlpt_app/features/settings/screens/settings_screen.dart';

void main() {
  group('SettingsScreen purchase integration', () {
    testWidgets('should display remove ads button when ads are shown',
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
              showAds: true,
              onRemoveAdsTap: () {},
              onRestorePurchaseTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('광고 제거'), findsOneWidget);
      expect(find.text('구매 복원'), findsOneWidget);
    });

    testWidgets('should hide purchase buttons when ads already removed',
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
              showAds: false,
              onRemoveAdsTap: () {},
              onRestorePurchaseTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('광고 제거'), findsNothing);
      expect(find.text('구매 복원'), findsNothing);
    });

    testWidgets('should call onRemoveAdsTap when button is tapped',
        (tester) async {
      bool tapped = false;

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
              showAds: true,
              onRemoveAdsTap: () => tapped = true,
              onRestorePurchaseTap: () {},
            ),
          ),
        ),
      );

      await tester.tap(find.text('광고 제거'));
      await tester.pumpAndSettle();

      expect(tapped, isTrue);
    });

    testWidgets('should call onRestorePurchaseTap when button is tapped',
        (tester) async {
      bool tapped = false;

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
              showAds: true,
              onRemoveAdsTap: () {},
              onRestorePurchaseTap: () => tapped = true,
            ),
          ),
        ),
      );

      await tester.tap(find.text('구매 복원'));
      await tester.pumpAndSettle();

      expect(tapped, isTrue);
    });
  });
}
