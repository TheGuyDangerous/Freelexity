import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../models/thread_part.dart';
import '../../../models/thread_section.dart';
import '../../../services/search/search_service.dart';
import '../../common/skeleton/soft_swap.dart';
import '../part_failed.dart';
import 'sources_section.dart';

class SourcesPart extends StatelessWidget {
  final ThreadSection section;
  final VoidCallback? onRetry;

  const SourcesPart({super.key, required this.section, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final found = section.searchResults ?? const [];
    final missing = section.loading.contains(ThreadPart.sources)
        ? max(0, SearchService.resultCount - found.length)
        : 0;

    if (section.failed.contains(ThreadPart.sources)) {
      return SoftSwap(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: PartFailed(
            problem: section.problem ?? context.l10n.threadQuestionFailed,
            onRetry: onRetry,
          ),
        ),
      );
    }
    return SoftSwap(
      child: found.length + missing == 0
          ? const SizedBox(width: double.infinity)
          : SourcesSection(searchResults: found, missing: missing),
    );
  }
}
