import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../screens/thread/thread_controller.dart';
import '../../common/keyboard_dismisser.dart';
import '../../model_picker/ask_for_model.dart';
import '../../model_picker/model_button.dart';
import 'follow_up_input.dart';

class FollowUpBar extends StatefulWidget {
  final ThreadController controller;

  const FollowUpBar({super.key, required this.controller});

  @override
  State<FollowUpBar> createState() => _FollowUpBarState();
}

class _FollowUpBarState extends State<FollowUpBar> {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  Future<void> _ask(String question) async {
    if (question.isEmpty || widget.controller.isLoading) return;
    dismissKeyboard();
    if (!await askForModel(context) || !mounted) return;
    unawaited(widget.controller.ask(context, question));
    _textController.clear();
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, child) => FollowUpInput(
        modelButton: const ModelButton(),
        controller: _textController,
        focusNode: _focusNode,
        isAnswering: widget.controller.isLoading,
        onSubmitted: _ask,
      ),
    );
  }
}
