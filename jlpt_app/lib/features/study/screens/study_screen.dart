import 'package:flutter/material.dart';
import 'package:jlpt_app/features/study/widgets/flashcard_widget.dart';
import 'package:jlpt_app/models/word.dart';
import 'package:jlpt_app/models/word_kanji.dart';
import 'package:jlpt_app/services/study_session_service.dart';

class StudyScreen extends StatefulWidget {
  final List<Word> words;
  final Map<int, List<WordKanji>> kanjiMap;
  final void Function(int wordId, StudyButton button)? onEvaluate;

  const StudyScreen({
    super.key,
    required this.words,
    this.kanjiMap = const {},
    this.onEvaluate,
  });

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  int _currentIndex = 0;
  bool _isFlipped = false;
  bool _isCompleted = false;

  Word get _currentWord => widget.words[_currentIndex];

  void _flipCard() {
    setState(() {
      _isFlipped = true;
    });
  }

  void _evaluate(StudyButton button) {
    widget.onEvaluate?.call(_currentWord.id, button);

    if (_currentIndex + 1 >= widget.words.length) {
      setState(() {
        _isCompleted = true;
      });
    } else {
      setState(() {
        _currentIndex++;
        _isFlipped = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isCompleted) {
      return _buildCompletionScreen();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('N${_currentWord.jlptLevel} 학습'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Progress indicator
            Text(
              '${_currentIndex + 1} / ${widget.words.length}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: (_currentIndex + 1) / widget.words.length,
            ),
            const SizedBox(height: 24),

            // Flashcard
            Expanded(
              child: FlashcardWidget(
                word: _currentWord,
                kanjiList: widget.kanjiMap[_currentWord.id] ?? const [],
                isFlipped: _isFlipped,
                onFlip: _isFlipped ? () {} : _flipCard,
              ),
            ),
            const SizedBox(height: 16),

            // Hint or evaluation buttons
            if (!_isFlipped)
              Text(
                '카드를 탭하세요',
                style: TextStyle(fontSize: 14, color: Colors.grey[500]),
              )
            else
              _buildEvaluationButtons(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildEvaluationButtons() {
    return Row(
      children: [
        Expanded(
          child: _EvalButton(
            label: '모르겠어요',
            color: Colors.red,
            onTap: () => _evaluate(StudyButton.again),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _EvalButton(
            label: '어려웠어요',
            color: Colors.orange,
            onTap: () => _evaluate(StudyButton.hard),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _EvalButton(
            label: '쉬웠어요',
            color: Colors.green,
            onTap: () => _evaluate(StudyButton.easy),
          ),
        ),
      ],
    );
  }

  Widget _buildCompletionScreen() {
    return Scaffold(
      appBar: AppBar(title: const Text('학습 결과')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, size: 80, color: Colors.green),
            const SizedBox(height: 24),
            const Text(
              '학습 완료!',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              '${widget.words.length}개 단어를 학습했습니다',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}

class _EvalButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _EvalButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(label, style: const TextStyle(fontSize: 14)),
    );
  }
}
