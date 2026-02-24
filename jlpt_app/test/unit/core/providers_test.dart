import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite/sqflite.dart';
import 'package:jlpt_app/core/providers.dart';
import 'package:jlpt_app/repositories/word_repository.dart';
import 'package:jlpt_app/repositories/review_repository.dart';
import 'package:jlpt_app/repositories/settings_repository.dart';
import 'package:jlpt_app/repositories/example_sentence_repository.dart';
import 'package:jlpt_app/services/statistics_service.dart';
import 'package:jlpt_app/services/study_session_service.dart';

class MockDatabase extends Mock implements Database {}

void main() {
  group('Providers', () {
    late ProviderContainer container;
    late MockDatabase mockDb;

    setUp(() {
      mockDb = MockDatabase();
      container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(mockDb)],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('databaseProvider throws when not overridden', () {
      final noOverride = ProviderContainer();
      addTearDown(noOverride.dispose);
      expect(
        () => noOverride.read(databaseProvider),
        throwsA(isA<UnimplementedError>()),
      );
    });

    test('databaseProvider returns overridden database', () {
      expect(container.read(databaseProvider), same(mockDb));
    });

    test('wordRepositoryProvider creates WordRepository', () {
      final repo = container.read(wordRepositoryProvider);
      expect(repo, isA<WordRepository>());
    });

    test('reviewRepositoryProvider creates ReviewRepository', () {
      final repo = container.read(reviewRepositoryProvider);
      expect(repo, isA<ReviewRepository>());
    });

    test('settingsRepositoryProvider creates SettingsRepository', () {
      final repo = container.read(settingsRepositoryProvider);
      expect(repo, isA<SettingsRepository>());
    });

    test('statisticsServiceProvider creates StatisticsService', () {
      final service = container.read(statisticsServiceProvider);
      expect(service, isA<StatisticsService>());
    });

    test('studySessionServiceProvider creates StudySessionService', () {
      final service = container.read(studySessionServiceProvider);
      expect(service, isA<StudySessionService>());
    });

    test('exampleSentenceRepositoryProvider creates ExampleSentenceRepository',
        () {
      final repo = container.read(exampleSentenceRepositoryProvider);
      expect(repo, isA<ExampleSentenceRepository>());
    });
  });
}
