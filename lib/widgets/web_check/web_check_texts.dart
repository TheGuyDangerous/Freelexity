class WebCheckTexts {
  final String title;
  final String message;
  final String again;
  final String solvedTitle;
  final String solvedMessage;
  final String stoppedTitle;
  final String stoppedMessage;
  final String cancel;
  final String back;
  final String openInBrowser;
  final String tryLater;
  final String Function(String address) secureAddress;

  const WebCheckTexts({
    required this.title,
    required this.message,
    required this.again,
    required this.solvedTitle,
    required this.solvedMessage,
    required this.stoppedTitle,
    required this.stoppedMessage,
    required this.cancel,
    required this.back,
    required this.openInBrowser,
    required this.tryLater,
    required this.secureAddress,
  });
}
