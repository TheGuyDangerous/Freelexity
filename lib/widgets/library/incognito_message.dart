import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../home/home_tabs.dart';
import 'message/library_message.dart';

class IncognitoMessage extends StatelessWidget {
  const IncognitoMessage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return LibraryMessage(
      icon: Iconsax.security,
      title: l10n.libraryIncognitoTitle,
      text: l10n.libraryIncognitoBody,
      hint: l10n.libraryIncognitoHint,
      buttonText: l10n.libraryGoToSettings,
      buttonTab: HomeTabs.settings,
    );
  }
}
