import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import 'web_check.dart';
import 'web_check_texts.dart';

class WebCheckAddress extends StatelessWidget {
  final WebCheck check;
  final WebCheckTexts texts;

  const WebCheckAddress({super.key, required this.check, required this.texts});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final address = check.address;

    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (check.isAside)
            IconButton(
              tooltip: texts.back,
              icon: const Icon(Iconsax.arrow_left_2, size: 20),
              onPressed: check.goBack,
            ),
          Icon(Iconsax.lock_1, size: 14, color: colors.primary),
          const SizedBox(width: 6),
          Flexible(
            child: Text.rich(
              TextSpan(
                text: address.host,
                children: [
                  TextSpan(
                    text: address.path,
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
              semanticsLabel: texts.secureAddress(address.host),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelLarge,
            ),
          ),
          SizedBox(width: check.isAside ? 48 : 0),
        ],
      ),
    );
  }
}
