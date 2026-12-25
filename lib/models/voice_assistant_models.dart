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

  static String defaultMessage(VoiceAssistantErrorKind kind) {
    switch (kind) {
      case VoiceAssistantErrorKind.permissionDenied:
        return 'Freelexity needs microphone access to hear you.';
      case VoiceAssistantErrorKind.speechUnavailable:
        return "Speech recognition isn't available on this device.";
      case VoiceAssistantErrorKind.noSpeech:
        return "I didn't catch that. Tap the circle and try again.";
      case VoiceAssistantErrorKind.speechFailed:
        return 'Something went wrong while listening. Please try again.';
      case VoiceAssistantErrorKind.notConfigured:
        return 'Add your API keys in Freelexity settings first.';
      case VoiceAssistantErrorKind.noResults:
        return "I couldn't find anything for that.";
      case VoiceAssistantErrorKind.searchFailed:
        return "Couldn't get an answer. Check your connection and try again.";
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
