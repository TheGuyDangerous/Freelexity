import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';

class LibrarySearchField extends StatelessWidget {
  final ValueChanged<String> onChanged;
  final VoidCallback onClosed;

  const LibrarySearchField({
    super.key,
    required this.onChanged,
    required this.onClosed,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      autofocus: true,
      decoration: InputDecoration(
        hintText: context.l10n.librarySearchHint,
        border: InputBorder.none,
        prefixIcon: const Icon(Iconsax.search_normal),
        suffixIcon: IconButton(
          icon: const Icon(Iconsax.close_circle),
          onPressed: onClosed,
        ),
      ),
      onChanged: onChanged,
    );
  }
}
