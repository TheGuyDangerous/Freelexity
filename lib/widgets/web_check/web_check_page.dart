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
    final isShort = MediaQuery.heightOf(context) < 700;

    return CustomScrollView(
      physics: const ClampingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: isShort ? 1.6 : double.infinity,
            child: Column(
              children: [
                WebCheckHeader(check: check, texts: texts),
                WebCheckAddress(check: check, texts: texts),
              ],
            ),
          ),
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
                      minHeight: isTyping ? 160 : 400,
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
