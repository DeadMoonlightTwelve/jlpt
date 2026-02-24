import 'package:sqflite/sqflite.dart';

class SettingsRepository {
  final Database _db;

  SettingsRepository(this._db);

  Future<String?> getString(String key) async {
    final results = await _db.query(
      'user_settings',
      where: 'key = ?',
      whereArgs: [key],
    );
    if (results.isEmpty) return null;
    return results.first['value'] as String;
  }

  Future<void> setString(String key, String value) async {
    await _db.insert(
      'user_settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> getInt(String key, {int defaultValue = 0}) async {
    final value = await getString(key);
    if (value == null) return defaultValue;
    return int.parse(value);
  }

  Future<void> setInt(String key, int value) async {
    await setString(key, value.toString());
  }

  Future<bool> getBool(String key, {bool defaultValue = false}) async {
    final value = await getString(key);
    if (value == null) return defaultValue;
    return value == 'true';
  }

  Future<void> setBool(String key, bool value) async {
    await setString(key, value.toString());
  }

  Future<List<String>> getStringList(String key) async {
    final value = await getString(key);
    if (value == null || value.isEmpty) return [];
    return value.split(',');
  }

  Future<void> setStringList(String key, List<String> values) async {
    await setString(key, values.join(','));
  }
}
