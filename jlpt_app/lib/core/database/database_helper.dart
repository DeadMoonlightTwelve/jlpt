import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'jlpt_words.db');

    final exists = await databaseExists(path);
    if (!exists) {
      await _copyDatabaseFromAssets(path);
    }

    return openDatabase(path);
  }

  static Future<void> _copyDatabaseFromAssets(String path) async {
    final byteData = await rootBundle.load('assets/jlpt_words.db');
    final bytes = byteData.buffer.asUint8List(
      byteData.offsetInBytes,
      byteData.lengthInBytes,
    );

    await Directory(dirname(path)).create(recursive: true);
    await File(path).writeAsBytes(bytes, flush: true);
  }
}
