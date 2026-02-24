import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite/sqflite.dart';
import 'package:jlpt_app/app.dart';
import 'package:jlpt_app/core/providers.dart';

class MockDatabase extends Mock implements Database {}

void main() {
  late MockDatabase mockDb;

  setUp(() {
    mockDb = MockDatabase();
    when(() => mockDb.rawQuery(any(), any()))
        .thenAnswer((_) async => [{'count': 0}]);
    when(() => mockDb.rawQuery(any()))
        .thenAnswer((_) async => []);
  });

  group('App Theme', () {
    testWidgets('should use light theme by default', (tester) async {
      await tester.pumpWidget(ProviderScope(
        overrides: [databaseProvider.overrideWithValue(mockDb)],
        child: const JlptApp(),
      ));

      final materialApp = tester.widget<MaterialApp>(
        find.byType(MaterialApp),
      );

      expect(materialApp.theme?.brightness, Brightness.light);
    });

    testWidgets('should have dark theme configured', (tester) async {
      await tester.pumpWidget(ProviderScope(
        overrides: [databaseProvider.overrideWithValue(mockDb)],
        child: const JlptApp(),
      ));

      final materialApp = tester.widget<MaterialApp>(
        find.byType(MaterialApp),
      );

      expect(materialApp.darkTheme, isNotNull);
      expect(materialApp.darkTheme?.brightness, Brightness.dark);
    });

    testWidgets('should use system theme mode', (tester) async {
      await tester.pumpWidget(ProviderScope(
        overrides: [databaseProvider.overrideWithValue(mockDb)],
        child: const JlptApp(),
      ));

      final materialApp = tester.widget<MaterialApp>(
        find.byType(MaterialApp),
      );

      expect(materialApp.themeMode, ThemeMode.system);
    });

    testWidgets('should use Material 3', (tester) async {
      await tester.pumpWidget(ProviderScope(
        overrides: [databaseProvider.overrideWithValue(mockDb)],
        child: const JlptApp(),
      ));

      final materialApp = tester.widget<MaterialApp>(
        find.byType(MaterialApp),
      );

      expect(materialApp.theme?.useMaterial3, isTrue);
      expect(materialApp.darkTheme?.useMaterial3, isTrue);
    });
  });
}
