import 'package:material_ui/material_ui.dart';

import 'l10n.dart';

class AppStringsSync extends StatelessWidget {
  final Widget child;

  const AppStringsSync({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    L10n.current = context.l10n;
    return child;
  }
}
