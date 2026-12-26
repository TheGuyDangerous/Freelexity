class SavedThread {
  final String query;
  final String summary;
  final List<Map<String, dynamic>> searchResults;
  final List<Map<String, dynamic>>? sections;

  const SavedThread({
    required this.query,
    required this.summary,
    required this.searchResults,
    this.sections,
  });

  factory SavedThread.fromJson(Map<String, dynamic> json) {
    final searchResults = json['searchResults'] as List<dynamic>;
    final sections = json['sections'] as List<dynamic>?;

    return SavedThread(
      query: json['query'] as String,
      summary: json['summary'] as String,
      searchResults: List<Map<String, dynamic>>.from(searchResults),
      sections: sections == null
          ? null
          : List<Map<String, dynamic>>.from(sections),
    );
  }
}
