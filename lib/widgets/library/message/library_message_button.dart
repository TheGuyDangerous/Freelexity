import 'package:material_ui/material_ui.dart';

import '../../../screens/home/home_screen_state.dart';
import '../../common/glass/glass_button.dart';

class LibraryMessageButton extends StatelessWidget {
  final String text;
  final int tab;

  const LibraryMessageButton({
    super.key,
    required this.text,
    required this.tab,
  });

  void _openTab(BuildContext context) {
    final home = context.findAncestorStateOfType<HomeScreenState>();
    home?.setCurrentIndex(tab);
  }

  @override
  Widget build(BuildContext context) {
    return GlassButton(
      text: text,
      onPressed: () => _openTab(context),
      fallback: FilledButton.tonal(
        onPressed: () => _openTab(context),
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
        child: Text(text),
      ),
    );
  }
}
