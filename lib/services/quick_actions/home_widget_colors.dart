import 'package:material_ui/material_ui.dart';

Map<String, Color> widgetColorRoles(ColorScheme scheme) => {
  'widget_surface': scheme.surfaceContainer,
  'widget_button': scheme.surfaceContainerHighest,
  'widget_button_pressed': Color.alphaBlend(
    scheme.onSurface.withValues(alpha: 0.07),
    scheme.surfaceContainerHighest,
  ),
  'widget_voice_button': scheme.secondaryContainer,
  'widget_on_surface': scheme.onSurface,
  'widget_on_surface_variant': scheme.onSurfaceVariant,
};
