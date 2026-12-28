import 'dart:convert';

import 'google_links.dart';

class GooglePage {
  static const int linksOfARealPage = 3;

  final Uri address;
  final String state;
  final bool isNew;
  final int links;
  final bool hasSearchPage;
  final bool isListComplete;
  final List<Map<String, dynamic>> results;
  final List<String> questions;

  const GooglePage({
    required this.address,
    required this.state,
    required this.isNew,
    required this.links,
    required this.hasSearchPage,
    this.isListComplete = false,
    required this.results,
    this.questions = const [],
  });

  static GooglePage? tryParse(String? reply) {
    if (reply == null) return null;
    try {
      final page = jsonDecode(reply) as Map<String, dynamic>;
      return GooglePage(
        address: Uri.parse(page['address'] as String),
        state: page['state'] as String,
        isNew: page['isNew'] as bool,
        links: page['links'] as int,
        hasSearchPage: page['hasSearchPage'] as bool,
        isListComplete: page['isListComplete'] == true,
        results: (page['results'] as List).cast<Map<String, dynamic>>(),
        questions: (page['questions'] as List? ?? const []).cast<String>(),
      );
    } on Object {
      return null;
    }
  }

  bool get isCheck => isGoogleCheck(address);

  bool get isRobotCheck => isCheck && address.path.startsWith('/sorry');

  bool get isLeft => address.scheme == 'about';

  bool get isOutsideSearch =>
      !isCheck && !isLeft && !address.path.startsWith('/search');

  bool get isComplete => state == 'complete';

  bool get isFinished => isComplete && hasSearchPage;

  bool get hasUnknownLayout =>
      state == 'complete' && results.isEmpty && links >= linksOfARealPage;

  bool get hasAllResults => state != 'loading' || isListComplete;

  bool hasEnough(int wanted) =>
      results.length > wanted || (results.isNotEmpty && hasAllResults);
}
