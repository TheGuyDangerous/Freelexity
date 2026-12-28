import 'package:flutter/widgets.dart';

class GlassTab {
  final String title;
  final IconData icon;
  final IconData selectedIcon;

  const GlassTab({
    required this.title,
    required this.icon,
    required this.selectedIcon,
  });

  Map<String, Object?> get look => {
    'title': title,
    'icon': icon.codePoint,
    'selectedIcon': selectedIcon.codePoint,
  };
}
