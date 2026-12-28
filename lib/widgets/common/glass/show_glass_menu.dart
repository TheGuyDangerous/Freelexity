import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';
import 'glass_menu_item.dart';
import 'native_look.dart';

Future<T?> showGlassMenu<T>({
  required BuildContext context,
  required List<GlassMenuItem<T>> items,
}) async {
  final box = context.findRenderObject()! as RenderBox;
  final place = box.localToGlobal(Offset.zero) & box.size;
  final index = await LiquidGlass.channel.invokeMethod<int>('menu', {
    ...nativeLook(context),
    'left': place.left,
    'top': place.top,
    'bottom': place.bottom,
    'width': place.width,
    'items': [for (final item in items) item.look],
  });
  return index == null ? null : items[index].value;
}
