import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite/sqflite.dart';
import 'package:jlpt_app/repositories/settings_repository.dart';

class MockDatabase extends Mock implements Database {}

void main() {
  late MockDatabase mockDb;
  late SettingsRepository repository;

  setUp(() {
    mockDb = MockDatabase();
    repository = SettingsRepository(mockDb);
  });

  group('SettingsRepository', () {
    group('getString', () {
      test('should return stored value for key', () async {
        when(() => mockDb.query(
              'user_settings',
              where: 'key = ?',
              whereArgs: ['daily_goal'],
            )).thenAnswer((_) async => [
              {'key': 'daily_goal', 'value': '20'},
            ]);

        final value = await repository.getString('daily_goal');

        expect(value, '20');
      });

      test('should return null when key does not exist', () async {
        when(() => mockDb.query(
              'user_settings',
              where: 'key = ?',
              whereArgs: ['missing_key'],
            )).thenAnswer((_) async => []);

        final value = await repository.getString('missing_key');

        expect(value, isNull);
      });
    });

    group('setString', () {
      test('should insert or replace a setting', () async {
        when(() => mockDb.insert(
              'user_settings',
              any(),
              conflictAlgorithm: ConflictAlgorithm.replace,
            )).thenAnswer((_) async => 1);

        await repository.setString('daily_goal', '20');

        verify(() => mockDb.insert(
              'user_settings',
              {'key': 'daily_goal', 'value': '20'},
              conflictAlgorithm: ConflictAlgorithm.replace,
            )).called(1);
      });
    });

    group('getInt', () {
      test('should return parsed int value', () async {
        when(() => mockDb.query(
              'user_settings',
              where: 'key = ?',
              whereArgs: ['daily_goal'],
            )).thenAnswer((_) async => [
              {'key': 'daily_goal', 'value': '20'},
            ]);

        final value = await repository.getInt('daily_goal');

        expect(value, 20);
      });

      test('should return default when key missing', () async {
        when(() => mockDb.query(
              'user_settings',
              where: 'key = ?',
              whereArgs: ['daily_goal'],
            )).thenAnswer((_) async => []);

        final value = await repository.getInt('daily_goal', defaultValue: 10);

        expect(value, 10);
      });
    });

    group('getBool', () {
      test('should return true for "true" string', () async {
        when(() => mockDb.query(
              'user_settings',
              where: 'key = ?',
              whereArgs: ['notifications_enabled'],
            )).thenAnswer((_) async => [
              {'key': 'notifications_enabled', 'value': 'true'},
            ]);

        final value = await repository.getBool('notifications_enabled');

        expect(value, isTrue);
      });

      test('should return false for "false" string', () async {
        when(() => mockDb.query(
              'user_settings',
              where: 'key = ?',
              whereArgs: ['notifications_enabled'],
            )).thenAnswer((_) async => [
              {'key': 'notifications_enabled', 'value': 'false'},
            ]);

        final value = await repository.getBool('notifications_enabled');

        expect(value, isFalse);
      });

      test('should return default when key missing', () async {
        when(() => mockDb.query(
              'user_settings',
              where: 'key = ?',
              whereArgs: ['notifications_enabled'],
            )).thenAnswer((_) async => []);

        final value = await repository.getBool(
          'notifications_enabled',
          defaultValue: true,
        );

        expect(value, isTrue);
      });
    });

    group('setInt', () {
      test('should store int as string', () async {
        when(() => mockDb.insert(
              'user_settings',
              any(),
              conflictAlgorithm: ConflictAlgorithm.replace,
            )).thenAnswer((_) async => 1);

        await repository.setInt('daily_goal', 25);

        verify(() => mockDb.insert(
              'user_settings',
              {'key': 'daily_goal', 'value': '25'},
              conflictAlgorithm: ConflictAlgorithm.replace,
            )).called(1);
      });
    });

    group('setBool', () {
      test('should store bool as string', () async {
        when(() => mockDb.insert(
              'user_settings',
              any(),
              conflictAlgorithm: ConflictAlgorithm.replace,
            )).thenAnswer((_) async => 1);

        await repository.setBool('notifications_enabled', true);

        verify(() => mockDb.insert(
              'user_settings',
              {'key': 'notifications_enabled', 'value': 'true'},
              conflictAlgorithm: ConflictAlgorithm.replace,
            )).called(1);
      });
    });

    group('getStringList', () {
      test('should return list split by comma', () async {
        when(() => mockDb.query(
              'user_settings',
              where: 'key = ?',
              whereArgs: ['notification_times'],
            )).thenAnswer((_) async => [
              {'key': 'notification_times', 'value': '08:00,12:00,20:00'},
            ]);

        final list = await repository.getStringList('notification_times');

        expect(list, ['08:00', '12:00', '20:00']);
      });

      test('should return empty list when key missing', () async {
        when(() => mockDb.query(
              'user_settings',
              where: 'key = ?',
              whereArgs: ['notification_times'],
            )).thenAnswer((_) async => []);

        final list = await repository.getStringList('notification_times');

        expect(list, isEmpty);
      });

      test('should return single-item list for single value', () async {
        when(() => mockDb.query(
              'user_settings',
              where: 'key = ?',
              whereArgs: ['notification_times'],
            )).thenAnswer((_) async => [
              {'key': 'notification_times', 'value': '20:00'},
            ]);

        final list = await repository.getStringList('notification_times');

        expect(list, ['20:00']);
      });
    });

    group('setStringList', () {
      test('should store list joined by comma', () async {
        when(() => mockDb.insert(
              'user_settings',
              any(),
              conflictAlgorithm: ConflictAlgorithm.replace,
            )).thenAnswer((_) async => 1);

        await repository.setStringList(
            'notification_times', ['08:00', '12:00', '20:00']);

        verify(() => mockDb.insert(
              'user_settings',
              {'key': 'notification_times', 'value': '08:00,12:00,20:00'},
              conflictAlgorithm: ConflictAlgorithm.replace,
            )).called(1);
      });
    });
  });
}
