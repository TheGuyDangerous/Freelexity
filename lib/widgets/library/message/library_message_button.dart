import 'package:material_ui/material_ui.dart';

import '../../../screens/home/home_screen_state.dart';

class LibraryMessageButton extends StatelessWidget {
  final String text;
  final int tab;

  const LibraryMessageButton({
    super.key,
    required this.text,
    required this.tab,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonal(
      onPressed: () {
        final home = context.findAncestorStateOfType<HomeScreenState>();
        home?.setCurrentIndex(tab);
      },
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
      child: Text(text),
    );
  }
}
