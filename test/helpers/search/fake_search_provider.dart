import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:freelexity/models/search_result.dart';
import 'package:freelexity/services/search/search_provider.dart';

class FakeSearchProvider implements SearchProvider {
  final List<String> queries = [];
  final List<String> imageQueries = [];
  List<SearchResult> results = [
    resultFrom('one.example', 'One', 'About one and what it is good for.'),
    resultFrom('two.example', 'Two', ''),
  ];
  List<ImageResult> images = const [
    ImageResult(url: 'https://img.example/jaguar.jpg', websiteName: 'img'),
  ];
  List<String> questions = [];
  Object? failure;
  Completer<void>? gate;
  IsCancelled isCancelled = neverCancelled;
  ValueChanged<List<SearchResult>>? onFound;

  @override
  SearchProviderType get type => SearchProviderType.google;

  @override
  Future<List<SearchResult>> search(
    String query, {
    int maxResults = 5,
    IsCancelled isCancelled = neverCancelled,
    ValueChanged<List<SearchResult>>? onFound,
  }) async {
    queries.add(query);
    this.onFound = onFound;
    this.isCancelled = isCancelled;
    await gate?.future;
    if (failure != null) throw failure!;
    return results;
  }

  @override
  List<String> questionsAbout(String query) => questions;

  @override
  Future<List<ImageResult>> searchImages(
    String query, {
    int maxResults = 5,
    IsCancelled isCancelled = neverCancelled,
  }) async {
    imageQueries.add(query);
    this.isCancelled = isCancelled;
    if (failure != null) throw failure!;
    return images;
  }
}

SearchResult resultFrom(
  String site,
  String title,
  String description, {
  bool isLinkHidden = false,
}) => SearchResult(
  title: title,
  url: isLinkHidden
      ? 'https://www.google.com/goto?url=$title'
      : 'https://$site/a',
  site: site,
  description: description,
  isLinkHidden: isLinkHidden,
  provider: SearchProviderType.google,
);
