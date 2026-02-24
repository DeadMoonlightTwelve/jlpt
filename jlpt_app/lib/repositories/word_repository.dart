import 'package:sqflite/sqflite.dart';
import 'package:jlpt_app/models/word.dart';
import 'package:jlpt_app/models/word_kanji.dart';

class WordRepository {
  final Database _db;

  WordRepository(this._db);

  Future<List<Word>> getWordsByLevel(int jlptLevel) async {
    final results = await _db.query(
      'words',
      where: 'jlpt_level = ?',
      whereArgs: [jlptLevel],
    );
    return results.map((map) => Word.fromMap(map)).toList();
  }

  Future<List<Word>> searchWords(String keyword) async {
    final results = await _db.query(
      'words',
      where: 'word LIKE ? OR reading LIKE ? OR meaning_ko LIKE ?',
      whereArgs: ['%$keyword%', '%$keyword%', '%$keyword%'],
    );
    return results.map((map) => Word.fromMap(map)).toList();
  }

  Future<List<WordKanji>> getKanjiForWord(int wordId) async {
    final results = await _db.query(
      'word_kanji',
      where: 'word_id = ?',
      whereArgs: [wordId],
    );
    return results.map((map) => WordKanji.fromMap(map)).toList();
  }

  Future<int> getWordCount(int jlptLevel) async {
    final results = await _db.rawQuery(
      'SELECT COUNT(*) as count FROM words WHERE jlpt_level = ?',
      [jlptLevel],
    );
    return results.first['count'] as int;
  }

  Future<Word?> getWordById(int id) async {
    final results = await _db.query(
      'words',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (results.isEmpty) return null;
    return Word.fromMap(results.first);
  }

  Future<List<Word>> getWordsByKanji(String kanji) async {
    final results = await _db.rawQuery(
      'SELECT w.* FROM words w '
      'JOIN word_kanji wk ON w.id = wk.word_id '
      'WHERE wk.kanji = ?',
      [kanji],
    );
    return results.map((map) => Word.fromMap(map)).toList();
  }
}
