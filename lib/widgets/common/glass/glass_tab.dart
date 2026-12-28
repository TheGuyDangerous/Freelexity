import 'package:flutter/widgets.dart';

class GlassTab {
  final String title;
  final IconData icon;

  const GlassTab({required this.title, required this.icon});

  Map<String, Object?> get look => {'title': title, 'icon': icon.codePoint};
}
