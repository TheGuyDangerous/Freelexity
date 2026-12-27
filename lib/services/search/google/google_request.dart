import 'package:flutter/foundation.dart';

import '../search_provider.dart';
import 'google_links.dart';
import 'google_page.dart';
import 'google_result.dart';

class GoogleRequest {
  final Uri address;
  final String scriptName;
  final int wanted;
  final IsCancelled isCancelled;
  final ValueChanged<GooglePage>? onPage;

  GoogleRequest.results(
    String query, {
    required this.wanted,
    required this.isCancelled,
    this.onPage,
  }) : address = googleSearchUrl(query),
       scriptName = 'results';

  GoogleRequest.images(
    String query, {
    required this.wanted,
    required this.isCancelled,
  }) : address = googleSearchUrl(query, forImages: true),
       scriptName = 'images',
       onPage = null;

  bool isAnsweredBy(GooglePage page) =>
      page.hasEnough(wanted) &&
      (page.state != 'loading' ||
          scriptName == 'images' ||
          hasEnoughSites(page, wanted));
}
