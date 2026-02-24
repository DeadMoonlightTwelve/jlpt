import 'package:sqflite/sqflite.dart';
import 'package:jlpt_app/models/example_sentence.dart';

class ExampleSentenceRepository {
  final Database _db;

  ExampleSentenceRepository(this._db);

  Future<List<ExampleSentence>> getSentencesForWord(int wordId) async {
    final results = await _db.rawQuery(
      'SELECT es.* FROM example_sentences es '
      'JOIN sentence_words sw ON es.id = sw.sentence_id '
      'WHERE sw.word_id = ?',
      [wordId],
    );
    return results.map((map) => ExampleSentence.fromMap(map)).toList();
  }

  Future<List<ExampleSentence>> getSentencesByLevel(int jlptLevel,
      {int limit = 5}) async {
    final results = await _db.rawQuery(
      'SELECT * FROM example_sentences WHERE jlpt_level_max = ? LIMIT ?',
      [jlptLevel, limit],
    );
    return results.map((map) => ExampleSentence.fromMap(map)).toList();
  }
}
