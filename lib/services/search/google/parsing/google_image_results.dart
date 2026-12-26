import 'package:html/dom.dart';

import '../../../../models/search_result.dart';
import 'google_image_sources.dart';

List<ImageResult> readGoogleImageResults(Document document, int maxResults) {
  final results = _toResults(imagesInTiles(document), maxResults);
  if (results.isNotEmpty) return results;
  return _toResults(imagesInScripts(document), maxResults);
}

List<ImageResult> _toResults(List<GoogleImage> images, int maxResults) {
  final results = <ImageResult>[];
  final seen = <String>{};
  for (final image in images) {
    if (results.length >= maxResults) break;
    if (!seen.add(image.url)) continue;

    var site = hostWithoutWww(image.pageUrl ?? '');
    if (site.isEmpty) site = hostWithoutWww(image.url);
    results.add(
      ImageResult(
        url: image.url,
        websiteName: site.isEmpty ? null : site,
        favicon: faviconFor(site),
      ),
    );
  }
  return results;
}
