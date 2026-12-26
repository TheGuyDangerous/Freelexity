import '../search/web_scraper_service.dart';

class PageExcerpt {
  final WebScraperService _scraper;
  final int maxLength;
  final Duration timeout;

  const PageExcerpt(
    this._scraper, {
    required this.maxLength,
    required this.timeout,
  });

  Future<String> read(String url) async {
    try {
      final text = await _scraper.scrapeContent(url).timeout(timeout);
      if (WebScraperService.isFailure(text)) return '';
      final trimmed = text.replaceAll(RegExp(r'\s+'), ' ').trim();
      return trimmed.length <= maxLength
          ? trimmed
          : trimmed.substring(0, maxLength);
    } catch (_) {
      return '';
    }
  }
}
