import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../utils/writable_markdown.dart';
import 'answer_text_style.dart';

class AnswerText extends StatelessWidget {
  final String text;
  final bool isBeingWritten;

  const AnswerText({
    super.key,
    required this.text,
    required this.isBeingWritten,
  });

  Future<void> _openLink(String? address) async {
    final url = Uri.tryParse(address ?? '');
    if (url != null && url.isScheme('https') && await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MarkdownBody(
      data: isBeingWritten ? writableMarkdown(text) : text,
      styleSheet: answerTextStyle(Theme.of(context)),
      softLineBreak: true,
      onTapLink: (text, address, title) => _openLink(address),
      imageBuilder: (address, title, description) => const SizedBox.shrink(),
    );
  }
}
