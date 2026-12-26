import '../../../l10n/l10n.dart';
import '../summarization_provider.dart';

enum ClaudeProblem {
  noKey,
  wrongKey,
  noCredit,
  modelMissing,
  tooLarge,
  rateLimited,
  tokenLimited,
  busy,
  offline,
  timeout,
  refused,
  empty,
  failed,
}

class ClaudeException extends SummarizationException {
  final ClaudeProblem problem;

  ClaudeException(this.problem, {String details = ''})
    : super(_text(problem, details));

  static String _text(ClaudeProblem problem, String details) {
    final l10n = L10n.current;
    return switch (problem) {
      ClaudeProblem.noKey => l10n.claudeNoKey,
      ClaudeProblem.wrongKey => l10n.claudeWrongKey,
      ClaudeProblem.noCredit => l10n.claudeNoCredit,
      ClaudeProblem.modelMissing => l10n.claudeModelMissing,
      ClaudeProblem.tooLarge => l10n.claudeTooLarge,
      ClaudeProblem.rateLimited => l10n.claudeRateLimited,
      ClaudeProblem.tokenLimited => l10n.claudeTokenLimited,
      ClaudeProblem.busy => l10n.claudeBusy,
      ClaudeProblem.offline => l10n.claudeOffline,
      ClaudeProblem.timeout => l10n.claudeTimeout,
      ClaudeProblem.refused => l10n.claudeRefused,
      ClaudeProblem.empty => l10n.claudeEmpty,
      ClaudeProblem.failed => l10n.claudeFailed(details),
    };
  }
}
