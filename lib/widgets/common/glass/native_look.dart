import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTheme;
import 'package:material_ui/material_ui.dart';

Map<String, Object?> nativeLook(BuildContext context) => {
  'isDark': Theme.of(context).brightness == Brightness.dark,
  'isRightToLeft': Directionality.of(context) == TextDirection.rtl,
  'tint': CupertinoTheme.of(context).primaryColor.toARGB32(),
};
