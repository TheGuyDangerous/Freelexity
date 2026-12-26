import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';

class ClearHistoryButton extends StatelessWidget {
  final VoidCallback onPressed;

  const ClearHistoryButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: FilledButton.tonal(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        child: Text(context.l10n.libraryClearAll),
      ),
    );
  }
}
