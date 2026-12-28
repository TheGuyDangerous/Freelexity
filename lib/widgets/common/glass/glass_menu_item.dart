import 'package:flutter/widgets.dart';

class GlassMenuItem<T> {
  final T value;
  final String title;
  final IconData? icon;
  final bool isSelected;
  final bool isDestructive;

  const GlassMenuItem({
    required this.value,
    required this.title,
    this.icon,
    this.isSelected = false,
    this.isDestructive = false,
  });

  Map<String, Object?> get look => {
    'title': title,
    'icon': icon?.codePoint,
    'isSelected': isSelected,
    'isDestructive': isDestructive,
  };
}
