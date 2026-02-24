import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jlpt_app/core/providers.dart';
import 'package:jlpt_app/features/home/screens/home_screen.dart';
import 'package:jlpt_app/features/study/screens/study_screen.dart';
import 'package:jlpt_app/features/word_list/screens/word_list_screen.dart';
import 'package:jlpt_app/features/statistics/screens/statistics_screen.dart';
import 'package:jlpt_app/features/settings/screens/settings_screen.dart';
import 'package:jlpt_app/models/word.dart';
import 'package:jlpt_app/models/word_kanji.dart';
import 'package:jlpt_app/services/statistics_service.dart';
import 'package:jlpt_app/services/study_session_service.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final router = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
    // Main shell with bottom navigation
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return _MainShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const _HomeScreenWrapper(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/statistics',
              builder: (context, state) => const _StatisticsScreenWrapper(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/settings',
              builder: (context, state) => const _SettingsScreenWrapper(),
            ),
          ],
        ),
      ],
    ),

    // Full-screen routes (no bottom nav)
    GoRoute(
      path: '/study/:level',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final level = int.parse(state.pathParameters['level']!);
        return _LevelMenuWrapper(level: level);
      },
    ),
    GoRoute(
      path: '/study/:level/flashcard',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final level = int.parse(state.pathParameters['level']!);
        return _StudyScreenWrapper(level: level);
      },
    ),
    GoRoute(
      path: '/study/:level/words',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final level = int.parse(state.pathParameters['level']!);
        return _WordListWrapper(level: level);
      },
    ),
  ],
);

/// Main shell with bottom navigation bar
class _MainShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const _MainShell({required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: '홈',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: '통계',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: '설정',
          ),
        ],
      ),
    );
  }
}

/// Level menu: choose between flashcard study or word list
class _LevelMenuScreen extends StatelessWidget {
  final int level;
  final int wordCount;

  const _LevelMenuScreen({required this.level, required this.wordCount});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('JLPT N$level')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 32),
            Text(
              'N$level',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '$wordCount개 단어',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 48),
            _MenuButton(
              icon: Icons.school,
              label: '학습 시작',
              subtitle: '플래시카드로 단어를 학습합니다',
              color: Colors.indigo,
              onTap: () => context.go('/study/$level/flashcard'),
            ),
            const SizedBox(height: 16),
            _MenuButton(
              icon: Icons.list_alt,
              label: '단어 목록',
              subtitle: '전체 단어를 검색하고 확인합니다',
              color: Colors.teal,
              onTap: () => context.go('/study/$level/words'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _MenuButton({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Wrapper widgets — ConsumerStatefulWidget, load data from providers
// ---------------------------------------------------------------------------

String _todayString() {
  final now = DateTime.now();
  return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
}

/// Home screen wrapper — loads level progress and last studied level
class _HomeScreenWrapper extends ConsumerStatefulWidget {
  const _HomeScreenWrapper();

  @override
  ConsumerState<_HomeScreenWrapper> createState() => _HomeScreenWrapperState();
}

class _HomeScreenWrapperState extends ConsumerState<_HomeScreenWrapper> {
  List<LevelProgress> _levelProgress = const [];
  int? _lastStudiedLevel;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final stats = ref.read(statisticsServiceProvider);
    final results = await Future.wait([
      stats.getLevelProgress(),
      stats.getLastStudiedLevel(),
    ]);
    if (!mounted) return;
    setState(() {
      _levelProgress = results[0] as List<LevelProgress>;
      _lastStudiedLevel = results[1] as int?;
    });
  }

  @override
  Widget build(BuildContext context) {
    return HomeScreen(
      onLevelTap: (level) => context.go('/study/$level'),
      levelProgress: _levelProgress,
      lastStudiedLevel: _lastStudiedLevel,
    );
  }
}

/// Statistics screen wrapper — loads streak, today count, daily counts, level progress
class _StatisticsScreenWrapper extends ConsumerStatefulWidget {
  const _StatisticsScreenWrapper();

  @override
  ConsumerState<_StatisticsScreenWrapper> createState() =>
      _StatisticsScreenWrapperState();
}

class _StatisticsScreenWrapperState
    extends ConsumerState<_StatisticsScreenWrapper> {
  int _streak = 0;
  int _todayCount = 0;
  List<DailyStudyCount> _dailyCounts = const [];
  List<LevelProgress> _levelProgress = const [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final stats = ref.read(statisticsServiceProvider);
    final today = _todayString();
    final results = await Future.wait([
      stats.getDailyStudyCounts(today: today, days: 7),
      stats.getStreak(today: today),
      stats.getTodayStudyCount(today: today),
      stats.getLevelProgress(),
    ]);
    if (!mounted) return;
    setState(() {
      _dailyCounts = results[0] as List<DailyStudyCount>;
      _streak = results[1] as int;
      _todayCount = results[2] as int;
      _levelProgress = results[3] as List<LevelProgress>;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return StatisticsScreen(
      streak: _streak,
      todayCount: _todayCount,
      dailyCounts: _dailyCounts,
      levelProgress: _levelProgress,
    );
  }
}

/// Settings screen wrapper — loads/saves settings from DB
class _SettingsScreenWrapper extends ConsumerStatefulWidget {
  const _SettingsScreenWrapper();

  @override
  ConsumerState<_SettingsScreenWrapper> createState() =>
      _SettingsScreenWrapperState();
}

class _SettingsScreenWrapperState
    extends ConsumerState<_SettingsScreenWrapper> {
  int _dailyGoal = 20;
  bool _notificationsEnabled = true;
  List<String> _notificationTimes = ['20:00'];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = ref.read(settingsRepositoryProvider);
    final results = await Future.wait([
      settings.getInt('daily_goal', defaultValue: 20),
      settings.getBool('notifications_enabled', defaultValue: true),
      settings.getStringList('notification_times'),
    ]);
    if (!mounted) return;
    final times = results[2] as List<String>;
    setState(() {
      _dailyGoal = results[0] as int;
      _notificationsEnabled = results[1] as bool;
      _notificationTimes = times.isEmpty ? ['20:00'] : times;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return SettingsScreen(
      dailyGoal: _dailyGoal,
      notificationsEnabled: _notificationsEnabled,
      notificationTimes: _notificationTimes,
      onDailyGoalChanged: (v) {
        setState(() => _dailyGoal = v);
        ref.read(settingsRepositoryProvider).setInt('daily_goal', v);
      },
      onNotificationsToggled: (v) {
        setState(() => _notificationsEnabled = v);
        ref.read(settingsRepositoryProvider).setBool('notifications_enabled', v);
      },
      onNotificationTimesChanged: (v) {
        setState(() => _notificationTimes = v);
        ref.read(settingsRepositoryProvider).setStringList('notification_times', v);
      },
      showAds: true,
      onRemoveAdsTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('인앱구매가 아직 연결되지 않았습니다')),
        );
      },
      onRestorePurchaseTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('구매 복원이 아직 연결되지 않았습니다')),
        );
      },
    );
  }
}

/// Level menu wrapper — loads word count from DB
class _LevelMenuWrapper extends ConsumerStatefulWidget {
  final int level;

  const _LevelMenuWrapper({required this.level});

  @override
  ConsumerState<_LevelMenuWrapper> createState() => _LevelMenuWrapperState();
}

class _LevelMenuWrapperState extends ConsumerState<_LevelMenuWrapper> {
  int _wordCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final count =
        await ref.read(wordRepositoryProvider).getWordCount(widget.level);
    if (!mounted) return;
    setState(() {
      _wordCount = count;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text('JLPT N${widget.level}')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return _LevelMenuScreen(level: widget.level, wordCount: _wordCount);
  }
}

/// Study screen wrapper — loads words + kanji from DB, handles evaluation
class _StudyScreenWrapper extends ConsumerStatefulWidget {
  final int level;

  const _StudyScreenWrapper({required this.level});

  @override
  ConsumerState<_StudyScreenWrapper> createState() =>
      _StudyScreenWrapperState();
}

class _StudyScreenWrapperState extends ConsumerState<_StudyScreenWrapper> {
  List<Word> _words = const [];
  Map<int, List<WordKanji>> _kanjiMap = const {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final wordRepo = ref.read(wordRepositoryProvider);
    final words = await wordRepo.getWordsByLevel(widget.level);

    final kanjiMap = <int, List<WordKanji>>{};
    for (final word in words) {
      final kanjiList = await wordRepo.getKanjiForWord(word.id);
      if (kanjiList.isNotEmpty) {
        kanjiMap[word.id] = kanjiList;
      }
    }

    if (!mounted) return;
    setState(() {
      _words = words;
      _kanjiMap = kanjiMap;
      _isLoading = false;
    });
  }

  void _onEvaluate(int wordId, StudyButton button) {
    final quality = StudySessionService.qualityFromButton(button);
    final today = _todayString();
    ref.read(studySessionServiceProvider).processAnswer(
          wordId: wordId,
          quality: quality,
          today: today,
        );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text('N${widget.level} 학습')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_words.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('N${widget.level} 학습')),
        body: const Center(child: Text('단어가 없습니다')),
      );
    }
    return StudyScreen(
      words: _words,
      kanjiMap: _kanjiMap,
      onEvaluate: _onEvaluate,
    );
  }
}

/// Word list wrapper — loads words from DB
class _WordListWrapper extends ConsumerStatefulWidget {
  final int level;

  const _WordListWrapper({required this.level});

  @override
  ConsumerState<_WordListWrapper> createState() => _WordListWrapperState();
}

class _WordListWrapperState extends ConsumerState<_WordListWrapper> {
  List<Word> _words = const [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final words =
        await ref.read(wordRepositoryProvider).getWordsByLevel(widget.level);
    if (!mounted) return;
    setState(() {
      _words = words;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text('N${widget.level} 단어 목록')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return WordListScreen(words: _words, level: widget.level);
  }
}
