import 'dart:async';

import 'package:freelexity/services/quick_actions/quick_action_router.dart';
import 'package:freelexity/services/quick_actions/quick_action_source.dart';

class FakeQuickActionSource implements QuickActionSource {
  final controller = StreamController<QuickAction>();

  void send(QuickAction action) => controller.add(action);

  @override
  Stream<QuickAction> launches() => controller.stream;
}
