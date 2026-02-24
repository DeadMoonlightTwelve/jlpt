import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import 'package:jlpt_app/repositories/word_repository.dart';
import 'package:jlpt_app/repositories/review_repository.dart';
import 'package:jlpt_app/repositories/settings_repository.dart';
import 'package:jlpt_app/repositories/example_sentence_repository.dart';
import 'package:jlpt_app/services/statistics_service.dart';
import 'package:jlpt_app/services/study_session_service.dart';

final databaseProvider = Provider<Database>((ref) => throw UnimplementedError(
      'databaseProvider must be overridden with a real Database instance',
    ));

final wordRepositoryProvider = Provider<WordRepository>(
    (ref) => WordRepository(ref.watch(databaseProvider)));

final reviewRepositoryProvider = Provider<ReviewRepository>(
    (ref) => ReviewRepository(ref.watch(databaseProvider)));

final settingsRepositoryProvider = Provider<SettingsRepository>(
    (ref) => SettingsRepository(ref.watch(databaseProvider)));

final statisticsServiceProvider = Provider<StatisticsService>(
    (ref) => StatisticsService(ref.watch(databaseProvider)));

final studySessionServiceProvider = Provider<StudySessionService>((ref) =>
    StudySessionService(
      wordRepository: ref.watch(wordRepositoryProvider),
      reviewRepository: ref.watch(reviewRepositoryProvider),
    ));

final exampleSentenceRepositoryProvider = Provider<ExampleSentenceRepository>(
    (ref) => ExampleSentenceRepository(ref.watch(databaseProvider)));
