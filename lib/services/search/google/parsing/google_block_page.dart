import 'package:html/dom.dart';

import 'google_dom.dart';
import '../../search_exceptions.dart';

SearchBlockReason? googleBlockReason(Document document, String html) {
  bool has(String selector) => document.querySelector(selector) != null;

  if (has('#rso, #islrg') || has('#search a h3, #main a h3')) return null;

  final text = cleanText(document.body?.text ?? '').toLowerCase();
  final title = cleanText(document.querySelector('title')?.text ?? '')
      .toLowerCase();

  if (has(
    'form#captcha-form, .g-recaptcha, #recaptcha, script[src*="recaptcha"]',
  )) {
    return SearchBlockReason.captcha;
  }
  if (text.contains('unusual traffic from your computer network') ||
      text.contains('sending automated queries') ||
      has('a[href*="/websearch/answer/86640"]')) {
    return SearchBlockReason.unusualTraffic;
  }
  if (has('form[action*="consent.google."]') ||
      title.startsWith('before you continue')) {
    return SearchBlockReason.consent;
  }
  if (html.contains('/httpservice/retry/enablejs') ||
      text.contains('your browser is not supported anymore') ||
      text.contains('your client does not have permission') ||
      has('a[href*="/websearch/answer/16515119"]')) {
    return SearchBlockReason.unsupportedClient;
  }
  return null;
}
