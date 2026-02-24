import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite/sqflite.dart';
import 'package:jlpt_app/app.dart';
import 'package:jlpt_app/core/providers.dart';

class MockDatabase extends Mock implements Database {}

void main() {
  testWidgets('App smoke test - should display home screen', (tester) async {
    final mockDb = MockDatabase();

    // HomeScreenWrapper calls getLevelProgress and getLastStudiedLevel
    when(() => mockDb.rawQuery(any(), any()))
        .thenAnswer((_) async => [{'count': 0}]);
    when(() => mockDb.rawQuery(any()))
        .thenAnswer((_) async => []);

    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(mockDb)],
      child: const JlptApp(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('JLPT 단어 학습'), findsOneWidget);
    expect(find.text('N5'), findsOneWidget);
  });
}
