import 'package:material_ui/material_ui.dart';

import 'web_check.dart';
import 'web_check_address.dart';
import 'web_check_frame.dart';
import 'web_check_header.dart';
import 'web_check_texts.dart';

class WebCheckPage extends StatelessWidget {
  final WebCheck check;
  final Widget page;
  final WebCheckTexts texts;
  final VoidCallback onCancel;

  const WebCheckPage({
    super.key,
    required this.check,
    required this.page,
    required this.texts,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final isTyping = MediaQuery.viewInsetsOf(context).bottom > 0;

    return CustomScrollView(
      physics: const ClampingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: WebCheckHeader(check: check, texts: texts),
        ),
        SliverToBoxAdapter(
          child: WebCheckAddress(check: check, texts: texts),
        ),
        SliverFillRemaining(
          hasScrollBody: false,
          child: SafeArea(
            top: false,
            minimum: const EdgeInsets.only(bottom: 8),
            child: Column(
              children: [
                Expanded(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: isTyping ? 160 : 320,
                    ),
                    child: WebCheckFrame(isSolved: check.isSolved, child: page),
                  ),
                ),
                const SizedBox(height: 4),
                TextButton(
                  onPressed: check.isSolved ? null : onCancel,
                  child: Text(texts.cancel),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
