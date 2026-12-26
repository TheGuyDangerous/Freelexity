import '../l10n/l10n.dart';
import '../utils/constants.dart';

enum VoiceAssistantStatus { idle, listening, processing, responding, error }

enum ProcessingStep { transcribing, searching, summarizing }

enum VoiceAssistantErrorKind {
  permissionDenied,
  speechUnavailable,
  noSpeech,
  speechFailed,
  notConfigured,
  noResults,
  searchFailed,
}

class VoiceAssistantError {
  const VoiceAssistantError(this.kind, this.message);

  final VoiceAssistantErrorKind kind;
  final String message;

  static String defaultMessage(VoiceAssistantErrorKind kind) {
    final l10n = L10n.current;
    switch (kind) {
      case VoiceAssistantErrorKind.permissionDenied:
        return l10n.assistantMicDenied(AppConstants.appName);
      case VoiceAssistantErrorKind.speechUnavailable:
        return l10n.assistantSpeechUnavailable;
      case VoiceAssistantErrorKind.noSpeech:
        return l10n.assistantNoSpeech;
      case VoiceAssistantErrorKind.speechFailed:
        return l10n.assistantSpeechFailed;
      case VoiceAssistantErrorKind.notConfigured:
        return l10n.assistantNotConfigured(AppConstants.appName);
      case VoiceAssistantErrorKind.noResults:
        return l10n.assistantNoResults;
      case VoiceAssistantErrorKind.searchFailed:
        return l10n.assistantSearchFailed;
    }
  }
}

class AnswerSource {
  const AnswerSource({
    required this.title,
    required this.url,
    this.snippet = '',
    this.content = '',
  });

  factory AnswerSource.fromSearchResult(Map<String, dynamic> result) {
    return AnswerSource(
      title: (result['title'] ?? '').toString(),
      url: (result['url'] ?? '').toString(),
      snippet: (result['description'] ?? '').toString(),
      content: (result['scrapedContent'] ?? '').toString(),
    );
  }

  final String title;
  final String url;
  final String snippet;
  final String content;

  String get host {
    final host = Uri.tryParse(url)?.host ?? '';
    return host.startsWith('www.') ? host.substring(4) : host;
  }

  Map<String, dynamic> toSearchResult() => {
    'title': title,
    'url': url,
    'description': snippet,
    'scrapedContent': content,
  };
}

class VoiceAnswer {
  const VoiceAnswer({
    required this.query,
    required this.summary,
    required this.spokenText,
    required this.sources,
  });

  final String query;

  final String summary;

  final String spokenText;
  final List<AnswerSource> sources;
}
