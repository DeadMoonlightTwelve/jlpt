import 'package:sqflite/sqflite.dart';
import 'package:jlpt_app/models/review_card.dart';
import 'package:jlpt_app/models/word.dart';

class ReviewRepository {
  final Database _db;

  ReviewRepository(this._db);

  Future<List<ReviewCard>> getDueCards(String today) async {
    final results = await _db.query(
      'review_cards',
      where: 'next_review_date <= ?',
      whereArgs: [today],
    );
    return results.map((map) => ReviewCard.fromMap(map)).toList();
  }

  Future<ReviewCard?> getCardByWordId(int wordId) async {
    final results = await _db.query(
      'review_cards',
      where: 'word_id = ?',
      whereArgs: [wordId],
    );
    if (results.isEmpty) return null;
    return ReviewCard.fromMap(results.first);
  }

  Future<int> createCard(ReviewCard card) async {
    final map = card.toMap();
    map.remove('id');
    return _db.insert('review_cards', map);
  }

  Future<void> updateCard(ReviewCard card) async {
    await _db.update(
      'review_cards',
      card.toMap(),
      where: 'id = ?',
      whereArgs: [card.id],
    );
  }

  Future<int> getLearnedCountByLevel(int jlptLevel) async {
    final results = await _db.rawQuery(
      'SELECT COUNT(*) as count FROM review_cards rc '
      'JOIN words w ON rc.word_id = w.id '
      'WHERE w.jlpt_level = ?',
      [jlptLevel],
    );
    return results.first['count'] as int;
  }

  Future<int> getDueCountByLevel(int jlptLevel, String today) async {
    final results = await _db.rawQuery(
      'SELECT COUNT(*) as count FROM review_cards rc '
      'JOIN words w ON rc.word_id = w.id '
      'WHERE w.jlpt_level = ? AND rc.next_review_date <= ?',
      [jlptLevel, today],
    );
    return results.first['count'] as int;
  }

  Future<void> logStudy({
    required int wordId,
    required int quality,
    required String studiedAt,
  }) async {
    await _db.insert('study_log', {
      'word_id': wordId,
      'quality': quality,
      'studied_at': studiedAt,
    });
  }

  Future<List<Word>> getNewWordsForLevel(int jlptLevel, int limit) async {
    final results = await _db.rawQuery(
      'SELECT w.* FROM words w '
      'LEFT JOIN review_cards rc ON w.id = rc.word_id '
      'WHERE w.jlpt_level = ? AND rc.id IS NULL '
      'ORDER BY w.id '
      'LIMIT ?',
      [jlptLevel, limit],
    );
    return results.map((map) => Word.fromMap(map)).toList();
  }
}
