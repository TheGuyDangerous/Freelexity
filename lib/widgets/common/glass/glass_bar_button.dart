import 'package:flutter/widgets.dart';

import 'glass_menu_item.dart';

class GlassBarButton {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final List<GlassMenuItem<VoidCallback>> menu;

  const GlassBarButton({
    required this.icon,
    required this.label,
    this.onPressed,
    this.menu = const [],
  });

  Map<String, Object?> get look => {
    'icon': icon.codePoint,
    'label': label,
    'style': 'plain',
    'isEnabled': true,
    'menu': [for (final item in menu) item.look],
  };
}
