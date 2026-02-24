import 'package:flutter/material.dart';
import 'package:jlpt_app/models/word.dart';

class WordListScreen extends StatefulWidget {
  final List<Word> words;
  final int level;

  const WordListScreen({
    super.key,
    required this.words,
    required this.level,
  });

  @override
  State<WordListScreen> createState() => _WordListScreenState();
}

class _WordListScreenState extends State<WordListScreen> {
  String _searchQuery = '';
  bool _isSearching = false;

  List<Word> get _filteredWords {
    if (_searchQuery.isEmpty) return widget.words;
    final q = _searchQuery.toLowerCase();
    return widget.words.where((w) {
      return w.word.toLowerCase().contains(q) ||
          w.reading.toLowerCase().contains(q) ||
          w.meaningKo.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredWords;

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: '검색...',
                  border: InputBorder.none,
                ),
                onChanged: (value) => setState(() => _searchQuery = value),
              )
            : Text('N${widget.level} 단어 목록'),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) _searchQuery = '';
              });
            },
          ),
        ],
      ),
      body: filtered.isEmpty
          ? const Center(
              child: Text(
                '검색 결과가 없습니다',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.separated(
              itemCount: filtered.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final word = filtered[index];
                return _WordListTile(word: word);
              },
            ),
    );
  }
}

class _WordListTile extends StatelessWidget {
  final Word word;

  const _WordListTile({required this.word});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        word.word,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
      subtitle: Text('${word.reading}  ·  ${word.meaningKo}'),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}
