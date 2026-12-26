import 'search_stage.dart';
import 'thread_part.dart';

class ThreadSection {
  final String query;
  final Set<ThreadPart> loading = {};
  final Set<ThreadPart> failed = {};
  String? summary;
  String? model;
  List<Map<String, dynamic>>? searchResults;
  List<String>? relatedQuestions;
  List<Map<String, String?>>? images;
  SearchStage stage = SearchStage.searching;
  bool isSlow = false;
  String? problem;

  ThreadSection({
    required this.query,
    this.summary,
    this.model,
    this.searchResults,
    this.relatedQuestions,
    this.images,
  });

  factory ThreadSection.fromJson(Map<String, dynamic> json) {
    final section = ThreadSection(
      query: json['query'] as String,
      summary: json['summary'] as String?,
      model: json['model'] as String?,
      searchResults: (json['searchResults'] as List<dynamic>?)
          ?.cast<Map<String, dynamic>>(),
      relatedQuestions: (json['relatedQuestions'] as List<dynamic>?)
          ?.cast<String>(),
      images: [
        for (final image in json['images'] as List<dynamic>? ?? [])
          Map<String, String?>.from(image as Map<dynamic, dynamic>),
      ],
    );
    if (section.summary == null) section.fail(null);
    return section;
  }

  bool get isSearching => loading.contains(ThreadPart.answer);

  bool get isAnswered => summary != null && !isSearching;

  void start() {
    summary = null;
    model = null;
    images = null;
    relatedQuestions = null;
    problem = null;
    stage = SearchStage.searching;
    isSlow = false;
    failed.clear();
    loading.addAll(ThreadPart.values);
  }

  void showSources(List<Map<String, dynamic>> found) {
    final known = {for (final row in searchResults ?? found) row['url']: row};
    final fresh = {for (final row in found) row['url']: row};
    final isSearching = loading.contains(ThreadPart.sources);
    searchResults = [
      for (final url in isSearching ? fresh.keys : known.keys)
        {
          ...?known[url],
          for (final MapEntry(:key, :value) in (fresh[url] ?? {}).entries)
            if (value != null && value != '') key: value,
        },
    ];
  }

  void fail(String? problem) {
    this.problem = problem;
    summary = null;
    loading.clear();
    final hasSources = searchResults?.isNotEmpty ?? false;
    failed.add(hasSources ? ThreadPart.answer : ThreadPart.sources);
  }

  Map<String, dynamic> toJson() => {
    'query': query,
    'summary': summary,
    'model': model,
    'searchResults': searchResults,
    'relatedQuestions': relatedQuestions,
    'images': images,
  };
}
