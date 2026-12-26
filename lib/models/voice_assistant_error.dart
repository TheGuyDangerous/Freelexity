import '../l10n/l10n.dart';
import '../utils/constants.dart';

enum VoiceAssistantErrorKind {
  permissionDenied,
  speechUnavailable,
  noSpeech,
  speechFailed,
  notConfigured,
  checkNeeded,
  noResults,
  searchFailed,
}

class VoiceAssistantError {
  final VoiceAssistantErrorKind kind;
  final String message;

  const VoiceAssistantError(this.kind, this.message);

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
      case VoiceAssistantErrorKind.checkNeeded:
        return l10n.searchCheckNeeded('Google', AppConstants.appName);
      case VoiceAssistantErrorKind.noResults:
        return l10n.assistantNoResults;
      case VoiceAssistantErrorKind.searchFailed:
        return l10n.assistantSearchFailed;
    }
  }
}
