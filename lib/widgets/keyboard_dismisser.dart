import 'package:material_ui/material_ui.dart';

import 'keyboard_dismisser_state.dart';

void dismissKeyboard() {
  final focus = FocusManager.instance.primaryFocus;
  if (focus is! FocusScopeNode) focus?.unfocus();
}

class KeyboardDismisser extends StatefulWidget {
  final Widget child;

  const KeyboardDismisser({super.key, required this.child});

  static const double barHeight = 44;

  @override
  State<KeyboardDismisser> createState() => KeyboardDismisserState();
}
