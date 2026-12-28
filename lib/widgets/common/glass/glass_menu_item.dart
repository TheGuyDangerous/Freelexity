import 'package:flutter/widgets.dart';

class GlassMenuItem<T> {
  final T value;
  final String title;
  final IconData? icon;
  final String? locale;
  final bool isSelected;
  final bool isDestructive;

  const GlassMenuItem({
    required this.value,
    required this.title,
    this.icon,
    this.locale,
    this.isSelected = false,
    this.isDestructive = false,
  });

  Map<String, Object?> get look => {
    'title': title,
    'icon': icon?.codePoint,
    'locale': locale,
    'isSelected': isSelected,
    'isDestructive': isDestructive,
  };
}
