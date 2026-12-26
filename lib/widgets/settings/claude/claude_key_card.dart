import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../screens/settings/claude_key_controller.dart';
import '../../../services/llm/claude/claude_api.dart';
import '../../../services/llm/claude/claude_key.dart';
import '../search/api_key_input.dart';
import 'claude_key_buttons.dart';
import 'claude_key_message.dart';
import 'saved_claude_key.dart';

class ClaudeKeyCard extends StatefulWidget {
  final ClaudeApi api;

  const ClaudeKeyCard({super.key, this.api = const ClaudeApi()});

  @override
  State<ClaudeKeyCard> createState() => _ClaudeKeyCardState();
}

class _ClaudeKeyCardState extends State<ClaudeKeyCard> {
  late final ClaudeKeyController _controller = ClaudeKeyController(
    api: widget.api,
  );

  @override
  void initState() {
    super.initState();
    _controller.load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_controller, _controller.field]),
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_controller.hasKey)
            const SavedClaudeKey()
          else
            ApiKeyInput(
              key: const Key('claude-key'),
              label: allowClaudeAccessToken
                  ? context.l10n.claudeCredentialLabel
                  : context.l10n.claudeKeyLabel,
              controller: _controller.field,
              icon: Iconsax.magic_star,
              isHidden: true,
              onChanged: () {},
            ),
          ClaudeKeyButtons(controller: _controller),
          if (_controller.message != null)
            ClaudeKeyMessage(
              text: _controller.message!,
              isGood: _controller.isWorking,
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
