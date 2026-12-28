import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoActivityIndicator;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../common/glass/glass_icon_button.dart';
import '../../common/question/question_button.dart';

class GlassSendButton extends StatelessWidget {
  final bool isAnswering;
  final VoidCallback? onPressed;

  const GlassSendButton({
    super.key,
    required this.isAnswering,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (isAnswering) {
      return const SizedBox.square(
        dimension: GlassIconButton.size,
        child: CupertinoActivityIndicator(),
      );
    }

    return QuestionButton(
      icon: Iconsax.send_1,
      label: context.l10n.searchSend,
      color: Theme.of(context).colorScheme.primary,
      isFilled: true,
      onPressed: onPressed,
    );
  }
}
