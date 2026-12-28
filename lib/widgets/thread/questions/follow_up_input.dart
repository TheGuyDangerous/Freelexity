import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';
import '../../common/question/question_box.dart';
import 'follow_up_field.dart';
import 'send_button.dart';

class FollowUpInput extends StatelessWidget {
  final Widget? modelButton;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final ValueChanged<String> onSubmitted;
  final bool isAnswering;

  const FollowUpInput({
    super.key,
    this.modelButton,
    required this.controller,
    this.focusNode,
    required this.onSubmitted,
    this.isAnswering = false,
  });

  @override
  Widget build(BuildContext context) {
    return QuestionBox(
      onTap: focusNode?.requestFocus,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: FollowUpField(
              controller: controller,
              focusNode: focusNode,
              onSubmitted: onSubmitted,
            ),
          ),
          Row(
            children: [
              if (LiquidGlass.isAvailable) const SizedBox(width: 12),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: modelButton,
                ),
              ),
              ListenableBuilder(
                listenable: controller,
                builder: (context, _) => SendButton(
                  isAnswering: isAnswering,
                  hasText: controller.text.isNotEmpty,
                  onPressed: () => onSubmitted(controller.text),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
