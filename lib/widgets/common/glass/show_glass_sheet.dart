import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoDynamicColor, kCupertinoModalBarrierColor;
import 'package:material_ui/material_ui.dart';

import '../../settings/common/settings_theme.dart';
import 'glass_sheet.dart';

Future<T?> showGlassSheet<T>({
  required BuildContext context,
  required Widget child,
}) => showModalBottomSheet<T>(
  context: Navigator.of(context).context,
  isScrollControlled: true,
  useSafeArea: true,
  elevation: 0,
  backgroundColor: Colors.transparent,
  barrierColor: CupertinoDynamicColor.resolve(
    kCupertinoModalBarrierColor,
    context,
  ),
  builder: (context) => SettingsTheme(child: GlassSheet(child: child)),
);
