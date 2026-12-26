import 'package:material_ui/material_ui.dart';

class AssistantScrim extends StatelessWidget {
  final VoidCallback onTap;

  const AssistantScrim({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: GestureDetector(
        key: const ValueKey('assistant-scrim'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: const ColoredBox(color: Color(0x66000000)),
      ),
    );
  }
}
