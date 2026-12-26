import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/search_result.dart';

class SearchProviderPicker extends StatelessWidget {
  final SearchProviderType selected;
  final ValueChanged<SearchProviderType> onSelected;

  const SearchProviderPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<SearchProviderType>(
      key: const Key('searchProviderPicker'),
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: SearchProviderType.brave,
          icon: const Icon(Iconsax.shield_search),
          label: Text(SearchProviderType.brave.shortLabel),
        ),
        ButtonSegment(
          value: SearchProviderType.google,
          icon: const Icon(Iconsax.global),
          label: Text(SearchProviderType.google.shortLabel),
        ),
      ],
      selected: {selected},
      onSelectionChanged: (selection) => onSelected(selection.first),
    );
  }
}
