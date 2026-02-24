import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:jlpt_app/repositories/settings_repository.dart';
import 'package:jlpt_app/services/purchase_service.dart';
import 'package:sqflite/sqflite.dart';

class MockDatabase extends Mock implements Database {}
class MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  late MockSettingsRepository mockSettings;
  late PurchaseService service;

  setUp(() {
    mockSettings = MockSettingsRepository();
    service = PurchaseService(settingsRepository: mockSettings);
  });

  group('PurchaseService', () {
    group('product ID', () {
      test('should have remove_ads product ID', () {
        expect(PurchaseService.removeAdsProductId, 'remove_ads');
      });
    });

    group('isAdRemoved', () {
      test('should return true when ad removal is purchased', () async {
        when(() => mockSettings.getBool(
              'ad_removed',
              defaultValue: false,
            )).thenAnswer((_) async => true);

        final result = await service.isAdRemoved();

        expect(result, isTrue);
      });

      test('should return false when ad removal is not purchased', () async {
        when(() => mockSettings.getBool(
              'ad_removed',
              defaultValue: false,
            )).thenAnswer((_) async => false);

        final result = await service.isAdRemoved();

        expect(result, isFalse);
      });
    });

    group('saveAdRemovalState', () {
      test('should save ad removal purchase as true', () async {
        when(() => mockSettings.setBool('ad_removed', true))
            .thenAnswer((_) async {});

        await service.saveAdRemovalState(true);

        verify(() => mockSettings.setBool('ad_removed', true)).called(1);
      });

      test('should save ad removal state as false', () async {
        when(() => mockSettings.setBool('ad_removed', false))
            .thenAnswer((_) async {});

        await service.saveAdRemovalState(false);

        verify(() => mockSettings.setBool('ad_removed', false)).called(1);
      });
    });

    group('session count tracking', () {
      test('should return stored session count', () async {
        when(() => mockSettings.getInt(
              'completed_sessions',
              defaultValue: 0,
            )).thenAnswer((_) async => 5);

        final count = await service.getCompletedSessionCount();

        expect(count, 5);
      });

      test('should return 0 when no sessions completed', () async {
        when(() => mockSettings.getInt(
              'completed_sessions',
              defaultValue: 0,
            )).thenAnswer((_) async => 0);

        final count = await service.getCompletedSessionCount();

        expect(count, 0);
      });

      test('should increment session count', () async {
        when(() => mockSettings.getInt(
              'completed_sessions',
              defaultValue: 0,
            )).thenAnswer((_) async => 5);
        when(() => mockSettings.setInt('completed_sessions', 6))
            .thenAnswer((_) async {});

        await service.incrementSessionCount();

        verify(() => mockSettings.setInt('completed_sessions', 6)).called(1);
      });
    });
  });
}
