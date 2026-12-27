import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../models/thread_part.dart';
import '../../../models/thread_section.dart';
import '../../common/skeleton/soft_swap.dart';
import '../part_failed.dart';
import 'image_section.dart';
import 'image_section_skeleton.dart';

class ImagesPart extends StatelessWidget {
  final ThreadSection section;
  final VoidCallback onRetry;

  const ImagesPart({super.key, required this.section, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final images = section.images ?? const [];

    return SoftSwap(
      child: section.loading.contains(ThreadPart.images)
          ? const ImageSectionSkeleton()
          : section.failed.contains(ThreadPart.images)
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: PartFailed(
                problem: context.l10n.threadImagesFailed,
                onRetry: onRetry,
              ),
            )
          : images.isEmpty
          ? const SizedBox(width: double.infinity)
          : ImageSection(images: images),
    );
  }
}
