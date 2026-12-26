import 'package:flutter/foundation.dart';

import '../../services/quick_actions/quick_action_router.dart';

class QuickActionDispatcher extends ChangeNotifier {
  QuickAction? _pending;

  QuickAction? get pending => _pending;

  void dispatch(QuickAction action) {
    _pending = action;
    notifyListeners();
  }

  QuickAction? takePending() {
    final action = _pending;
    _pending = null;
    return action;
  }
}
