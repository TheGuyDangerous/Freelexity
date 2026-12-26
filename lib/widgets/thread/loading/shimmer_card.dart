import 'package:material_ui/material_ui.dart';

class ShimmerCard extends StatelessWidget {
  final EdgeInsets margin;
  final List<Widget> children;

  const ShimmerCard({super.key, required this.margin, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: children,
      ),
    );
  }
}
