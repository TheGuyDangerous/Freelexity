class ThreadSection {
  final String query;
  String? summary;
  List<Map<String, dynamic>>? searchResults;
  List<String>? relatedQuestions;
  List<Map<String, String?>>? images;
  bool failed;
  String? problem;

  ThreadSection({
    required this.query,
    this.summary,
    this.searchResults,
    this.relatedQuestions,
    this.images,
    this.failed = false,
    this.problem,
  });

  factory ThreadSection.fromJson(Map<String, dynamic> json) {
    return ThreadSection(
      query: json['query'] as String,
      summary: json['summary'] as String?,
      searchResults: (json['searchResults'] as List<dynamic>?)
          ?.map((item) => item as Map<String, dynamic>)
          .toList(),
      relatedQuestions: (json['relatedQuestions'] as List<dynamic>?)
          ?.map((item) => item as String)
          .toList(),
      images: (json['images'] as List<dynamic>?)
          ?.map(
            (item) => Map<String, String?>.from(item as Map<dynamic, dynamic>),
          )
          .toList(),
      failed: json['summary'] == null,
    );
  }

  Map<String, dynamic> toJson() => {
    'query': query,
    'summary': summary,
    'searchResults': searchResults,
    'relatedQuestions': relatedQuestions,
    'images': images,
  };
}
