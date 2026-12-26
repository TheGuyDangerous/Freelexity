import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../home/home_tabs.dart';
import 'message/library_message.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return LibraryMessage(
      icon: Iconsax.document_text,
      title: l10n.libraryEmptyTitle,
      text: l10n.libraryEmptyBody,
      buttonText: l10n.libraryStartSearching,
      buttonTab: HomeTabs.search,
    );
  }
}
