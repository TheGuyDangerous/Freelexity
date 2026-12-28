import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../utils/liquid_glass.dart';
import '../../common/glass/glass_icon_button.dart';
import '../../common/glass/glass_style.dart';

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
      textAlignVertical: LiquidGlass.isAvailable
          ? TextAlignVertical.center
          : null,
      decoration: InputDecoration(
        hintText: context.l10n.librarySearchHint,
        border: InputBorder.none,
        prefixIcon: const Icon(Iconsax.search_normal),
        suffixIcon: GlassIconButton(
          icon: Iconsax.close_circle,
          label: context.l10n.librarySearchClose,
          style: GlassStyle.plain,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          onPressed: onClosed,
          fallback: IconButton(
            icon: const Icon(Iconsax.close_circle),
            onPressed: onClosed,
          ),
        ),
      ),
      onChanged: onChanged,
    );
  }
}
