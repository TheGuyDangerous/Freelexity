import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';
import 'glass_alert_action.dart';
import 'native_look.dart';

Future<T?> showGlassAlert<T>({
  required BuildContext context,
  required String title,
  required String text,
  required List<GlassAlertAction<T>> actions,
  required WidgetBuilder fallback,
}) async {
  if (!LiquidGlass.isAvailable) {
    return showDialog<T>(context: context, builder: fallback);
  }
  final index = await LiquidGlass.channel.invokeMethod<int>('alert', {
    ...nativeLook(context),
    'title': title,
    'text': text,
    'actions': [for (final action in actions) action.look],
  });
  return index == null ? null : actions[index].value;
}
