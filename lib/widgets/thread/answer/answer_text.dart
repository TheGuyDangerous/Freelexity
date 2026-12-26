import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../utils/linked_sources.dart';
import '../../../utils/writable_markdown.dart';
import '../sources/source_details_sheet.dart';
import 'answer_table_width.dart';
import 'answer_text_style.dart';

class AnswerText extends StatelessWidget {
  final String text;
  final bool isBeingWritten;
  final List<Map<String, dynamic>> sources;

  const AnswerText({
    super.key,
    required this.text,
    required this.isBeingWritten,
    required this.sources,
  });

  Future<void> _openLink(BuildContext context, String? address) async {
    final source = linkedSource(address);
    if (source != null) return showSourceDetails(context, sources[source - 1]);
    final url = Uri.tryParse(address ?? '');
    if (url != null && url.isScheme('https') && await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MarkdownBody(
      data: linkedSources(
        isBeingWritten ? writableMarkdown(text) : text,
        sources.length,
      ),
      styleSheet: answerTextStyle(context)
          .copyWith(tableColumnWidth: answerTableWidth(context, text)),
      softLineBreak: true,
      onTapLink: (text, address, title) => _openLink(context, address),
      imageBuilder: (address, title, description) => const SizedBox.shrink(),
    );
  }
}
