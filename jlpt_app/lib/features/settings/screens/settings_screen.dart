import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  final int dailyGoal;
  final bool notificationsEnabled;
  final List<String> notificationTimes;
  final ValueChanged<int> onDailyGoalChanged;
  final ValueChanged<bool> onNotificationsToggled;
  final ValueChanged<List<String>> onNotificationTimesChanged;
  final bool showAds;
  final VoidCallback? onRemoveAdsTap;
  final VoidCallback? onRestorePurchaseTap;

  const SettingsScreen({
    super.key,
    required this.dailyGoal,
    required this.notificationsEnabled,
    required this.notificationTimes,
    required this.onDailyGoalChanged,
    required this.onNotificationsToggled,
    required this.onNotificationTimesChanged,
    this.showAds = false,
    this.onRemoveAdsTap,
    this.onRestorePurchaseTap,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('설정')),
      body: ListView(
        children: [
          // Daily goal section
          const _SectionHeader(title: '학습'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '일일 새 단어 수',
                      style: TextStyle(fontSize: 16),
                    ),
                    Text(
                      '$dailyGoal',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: dailyGoal.toDouble(),
                  min: 5,
                  max: 50,
                  divisions: 9,
                  label: '$dailyGoal',
                  onChanged: (value) => onDailyGoalChanged(value.round()),
                ),
              ],
            ),
          ),

          const Divider(),

          // Notifications section
          const _SectionHeader(title: '알림'),
          SwitchListTile(
            title: const Text('학습 알림'),
            subtitle: const Text('매일 학습 시간을 알려드립니다'),
            value: notificationsEnabled,
            onChanged: onNotificationsToggled,
          ),

          if (notificationsEnabled) ...[
            ...notificationTimes.asMap().entries.map((entry) {
              final index = entry.key;
              final time = entry.value;
              return ListTile(
                title: const Text('알림 시간'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      time,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: () {
                        final updated = List<String>.from(notificationTimes)
                          ..removeAt(index);
                        onNotificationTimesChanged(updated);
                      },
                    ),
                  ],
                ),
                onTap: () => _showTimePicker(context, index, time),
              );
            }),
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text('알림 시간 추가'),
              onTap: () => _addTimePicker(context),
            ),
          ],

          if (showAds) ...[
            const Divider(),

            const _SectionHeader(title: '구독'),
            ListTile(
              leading: const Icon(Icons.remove_circle_outline),
              title: const Text('광고 제거'),
              subtitle: const Text('인앱구매로 모든 광고를 제거합니다'),
              onTap: onRemoveAdsTap,
            ),
            ListTile(
              leading: const Icon(Icons.restore),
              title: const Text('구매 복원'),
              subtitle: const Text('이전 구매를 복원합니다'),
              onTap: onRestorePurchaseTap,
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showTimePicker(
      BuildContext context, int index, String currentTime) async {
    final parts = currentTime.split(':');
    final initialTime = TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );

    final picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );

    if (picked != null) {
      final formatted =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      final updated = List<String>.from(notificationTimes);
      updated[index] = formatted;
      onNotificationTimesChanged(updated);
    }
  }

  Future<void> _addTimePicker(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 20, minute: 0),
    );

    if (picked != null) {
      final formatted =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      final updated = List<String>.from(notificationTimes)..add(formatted);
      onNotificationTimesChanged(updated);
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
