import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';
import '../../common/glass/show_glass_sheet.dart';
import 'source_details.dart';

void showSourceDetails(BuildContext context, Map<String, dynamic> source) {
  if (LiquidGlass.isAvailable) {
    showGlassSheet<void>(
      context: context,
      child: SingleChildScrollView(child: SourceDetails(source: source)),
    );
    return;
  }
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * 0.8,
    ),
    builder: (context) => SourceDetailsSheet(source: source),
  );
}

class SourceDetailsSheet extends StatelessWidget {
  final Map<String, dynamic> source;

  const SourceDetailsSheet({super.key, required this.source});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(child: SourceDetails(source: source)),
      ),
    );
  }
}
