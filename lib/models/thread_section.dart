import '../services/search/direct/needs_no_search.dart';
import '../utils/merge_sources.dart';
import 'search_stage.dart';
import 'thread_part.dart';

class ThreadSection {
  final String query;
  final Set<ThreadPart> loading = {};
  final Set<ThreadPart> failed = {};
  String? summary;
  String? cutOffSummary;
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
    isSlow = false;
    failed.clear();
    final isChat = needsNoSearch(query);
    stage = isChat ? SearchStage.summarizing : SearchStage.searching;
    loading.addAll(isChat ? {ThreadPart.answer} : ThreadPart.values);
  }

  void showStage(SearchStage newStage) {
    stage = newStage;
    isSlow = false;
    if (stage != SearchStage.searching) loading.remove(ThreadPart.sources);
  }

  void showDraft(Map<String, dynamic> draft) {
    searchResults = mergeSources(
      searchResults,
      draft['searchResults'] as List<Map<String, dynamic>>,
      mayGrow: loading.contains(ThreadPart.sources),
    );
    model = draft['model'] as String? ?? model;
    final questions = draft['relatedQuestions'] as List<String>? ?? const [];
    if (questions.isNotEmpty) relatedQuestions = questions;
  }

  void fail(String? problem) {
    this.problem = problem;
    summary = null;
    model = null;
    loading.clear();
    final hasSources = searchResults?.isNotEmpty ?? false;
    failed.add(hasSources ? ThreadPart.answer : ThreadPart.sources);
  }

  Map<String, dynamic> toJson() => {
    'query': query,
    'summary': isAnswered ? summary : cutOffSummary,
    'model': model,
    'searchResults': searchResults,
    'relatedQuestions': relatedQuestions,
    'images': images,
  };
}
