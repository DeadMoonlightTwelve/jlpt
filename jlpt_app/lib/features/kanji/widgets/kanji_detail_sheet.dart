import 'package:flutter/material.dart';
import 'package:jlpt_app/models/word.dart';
import 'package:jlpt_app/models/word_kanji.dart';

class KanjiDetailSheet extends StatelessWidget {
  final WordKanji kanji;
  final List<Word> relatedWords;

  const KanjiDetailSheet({
    super.key,
    required this.kanji,
    required this.relatedWords,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      minChildSize: 0.3,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                children: [
                  Text(
                    kanji.kanji,
                    style: const TextStyle(
                        fontSize: 72, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    kanji.kanjiMeaning,
                    style: const TextStyle(fontSize: 18),
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: relatedWords.isEmpty
                  ? const Center(child: Text('관련 단어 없음'))
                  : ListView.builder(
                      controller: scrollController,
                      itemCount: relatedWords.length,
                      itemBuilder: (context, index) {
                        final word = relatedWords[index];
                        return ListTile(
                          title: Text(word.word),
                          subtitle: Text(
                              '${word.reading}  ·  ${word.meaningKo}'),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
