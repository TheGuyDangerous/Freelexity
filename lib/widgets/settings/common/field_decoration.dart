import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';

InputDecoration fieldDecoration(String label, {String? hint, Widget? suffix}) {
  final isGlass = LiquidGlass.isAvailable;

  return InputDecoration(
    labelText: label,
    hintText: hint,
    suffixIcon: suffix,
    floatingLabelBehavior: isGlass ? FloatingLabelBehavior.always : null,
    contentPadding: isGlass
        ? const EdgeInsets.symmetric(horizontal: 16, vertical: 10)
        : null,
    border: isGlass ? InputBorder.none : null,
  );
}
