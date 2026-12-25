import '../l10n/l10n.dart';
import '../utils/constants.dart';

/// What the voice assistant is doing right now. The voice circle has one look
/// per status (see `VoiceCircle`).
enum VoiceAssistantStatus {
  /// Waiting for the user. Also the state after an answer has been spoken.
  idle,

  /// The microphone is open and speech is being recognised.
  listening,

  /// Turning the request into an answer (see [ProcessingStep]).
  processing,

  /// The answer is being read out loud.
  responding,

  /// Something went wrong; see `VoiceAssistantController.error`.
  error,
}

/// The part of [VoiceAssistantStatus.processing] that is running.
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

  /// The message for [kind] in the app's language.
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

/// One web page an answer was built from.
class AnswerSource {
  const AnswerSource({
    required this.title,
    required this.url,
    this.snippet = '',
    this.content = '',
  });

  /// Reads a Brave or Google result map as returned by `SearchService`.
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

  /// The site name to show on a source chip, without a leading `www.`.
  String get host {
    final host = Uri.tryParse(url)?.host ?? '';
    return host.startsWith('www.') ? host.substring(4) : host;
  }

  /// The map shape `ThreadScreen` and `SourcesSection` expect.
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

  /// The full (markdown) summary, as shown in the app.
  final String summary;

  /// The short plain-text version that is read out loud.
  final String spokenText;
  final List<AnswerSource> sources;
}
