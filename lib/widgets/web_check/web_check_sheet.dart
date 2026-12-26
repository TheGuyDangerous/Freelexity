import 'package:material_ui/material_ui.dart';

import 'web_check.dart';
import 'web_check_sheet_state.dart';
import 'web_check_texts.dart';

Future<void> showWebCheckSheet(
  BuildContext context, {
  required WebCheck check,
  required Widget page,
  required WebCheckTexts texts,
  required ValueChanged<Uri> onOpenInBrowser,
}) {
  final screen = MediaQuery.of(context);
  final isShort = screen.size.height < 700;
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    constraints: BoxConstraints(
      maxWidth: 640,
      maxHeight: isShort ? double.infinity : screen.size.height * 0.88,
    ),
    isScrollControlled: true,
    isDismissible: false,
    showDragHandle: true,
    useSafeArea: true,
    sheetAnimationStyle: screen.disableAnimations
        ? AnimationStyle.noAnimation
        : null,
    builder: (context) => WebCheckSheet(
      check: check,
      page: page,
      texts: texts,
      onOpenInBrowser: onOpenInBrowser,
    ),
  );
}

class WebCheckSheet extends StatefulWidget {
  final WebCheck check;
  final Widget page;
  final WebCheckTexts texts;
  final ValueChanged<Uri> onOpenInBrowser;

  const WebCheckSheet({
    super.key,
    required this.check,
    required this.page,
    required this.texts,
    required this.onOpenInBrowser,
  });

  @override
  State<WebCheckSheet> createState() => WebCheckSheetState();
}
