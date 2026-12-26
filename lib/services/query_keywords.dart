final RegExp _punctuation = RegExp('[,.;:!?(){}\\[\\]<>"\']');

List<String> queryKeywords(String context) {
  final counts = <String, int>{};
  for (final part in context.replaceAll(_punctuation, ' ').split(' ')) {
    final word = part.trim().toLowerCase();
    if (word.length > 3 && !_stopWords.contains(word)) {
      counts[word] = (counts[word] ?? 0) + 1;
    }
  }
  return counts.keys.toList()..sort((a, b) => counts[b]! - counts[a]!);
}

const Set<String> _stopWords = {
  'the',
  'and',
  'for',
  'with',
  'that',
  'this',
  'are',
  'was',
  'were',
  'have',
  'has',
  'had',
  'not',
  'but',
  'what',
  'when',
  'where',
  'how',
  'who',
  'which',
  'from',
  'they',
  'them',
  'their',
  'there',
  'here',
  'about',
  'into',
  'over',
  'after',
  'before',
  'between',
};
