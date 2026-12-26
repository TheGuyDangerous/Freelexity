import 'package:material_ui/material_ui.dart';

import 'quick_action_listener_state.dart';

class QuickActionListener extends StatefulWidget {
  final VoidCallback onFocusSearch;
  final VoidCallback onStartVoice;
  final ValueChanged<String> onQuery;
  final Widget child;

  const QuickActionListener({
    super.key,
    required this.onFocusSearch,
    required this.onStartVoice,
    required this.onQuery,
    required this.child,
  });

  @override
  State<QuickActionListener> createState() => QuickActionListenerState();
}
