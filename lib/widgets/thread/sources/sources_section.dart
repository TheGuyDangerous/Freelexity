import 'package:material_ui/material_ui.dart';

import 'source_list.dart';
import 'sources_header.dart';

class SourcesSection extends StatefulWidget {
  final List<Map<String, dynamic>> searchResults;
  final int missing;

  const SourcesSection({
    super.key,
    required this.searchResults,
    this.missing = 0,
  });

  @override
  State<SourcesSection> createState() => SourcesSectionState();
}

class SourcesSectionState extends State<SourcesSection> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () => setState(() => _isExpanded = !_isExpanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: _isExpanded ? null : 80,
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            SourcesHeader(
              searchResults: widget.searchResults,
              missing: widget.missing,
              isExpanded: _isExpanded,
            ),
            if (_isExpanded)
              SourceList(
                searchResults: widget.searchResults,
                missing: widget.missing,
              ),
          ],
        ),
      ),
    );
  }
}
