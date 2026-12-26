import 'package:freelexity/services/search/web_scraper_service.dart';
import 'package:http/http.dart' as http;

import 'json_replies.dart';

WebScraperService scraperReturning(String html, {int status = 200}) =>
    WebScraperService(client: replyingClient(http.Response(html, status)));
