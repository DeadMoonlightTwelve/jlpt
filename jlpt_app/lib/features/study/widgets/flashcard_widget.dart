import 'package:flutter/material.dart';
import 'package:jlpt_app/models/word.dart';
import 'package:jlpt_app/models/word_kanji.dart';
import 'package:jlpt_app/models/example_sentence.dart';

class FlashcardWidget extends StatelessWidget {
  final Word word;
  final List<WordKanji> kanjiList;
  final bool isFlipped;
  final VoidCallback onFlip;
  final void Function(WordKanji)? onKanjiTap;
  final List<ExampleSentence> sentences;

  const FlashcardWidget({
    super.key,
    required this.word,
    required this.kanjiList,
    required this.isFlipped,
    required this.onFlip,
    this.onKanjiTap,
    this.sentences = const [],
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onFlip,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          child: isFlipped ? _buildBack() : _buildFront(),
        ),
      ),
    );
  }

  Widget _buildFront() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          word.word,
          style: const TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildBack() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          word.word,
          style: const TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          word.reading,
          style: TextStyle(
            fontSize: 24,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          word.meaningKo,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w500,
          ),
        ),
        if (kanjiList.isNotEmpty) ...[
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 8),
          ...kanjiList.map((k) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: GestureDetector(
                  onTap: () => onKanjiTap?.call(k),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        k.kanji,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: onKanjiTap != null
                              ? Colors.blue[700]
                              : null,
                          decoration: onKanjiTap != null
                              ? TextDecoration.underline
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        k.kanjiMeaning,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              )),
        ],
        if (sentences.isNotEmpty) ...[
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 8),
          const Text(
            '예문',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          ...sentences.take(2).map((s) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.japanese,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    if (s.reading != null)
                      Text(
                        s.reading!,
                        style: TextStyle(
                            fontSize: 13, color: Colors.grey[600]),
                      ),
                    Text(
                      s.meaningEn,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              )),
        ],
      ],
    );
  }
}
