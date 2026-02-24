import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jlpt_app/app.dart';
import 'package:jlpt_app/core/database/database_helper.dart';
import 'package:jlpt_app/core/providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final db = await DatabaseHelper.database;
    runApp(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const JlptApp(),
    ));
  } catch (e, st) {
    log('DB initialization failed', error: e, stackTrace: st);
    runApp(MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'DB 초기화 실패:\n$e',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red, fontSize: 16),
            ),
          ),
        ),
      ),
    ));
  }
}
