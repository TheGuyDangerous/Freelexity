final RegExp _betweenWords = RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true);

List<String> wordsOf(String text) => text
    .toLowerCase()
    .split(_betweenWords)
    .where((word) => word.isNotEmpty)
    .toList();
