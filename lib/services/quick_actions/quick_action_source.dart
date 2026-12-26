import 'package:home_widget/home_widget.dart';

import 'quick_action_router.dart';

abstract interface class QuickActionSource {
  Stream<QuickAction> launches();
}

class HomeWidgetQuickActionSource implements QuickActionSource {
  const HomeWidgetQuickActionSource();

  @override
  Stream<QuickAction> launches() =>
      HomeWidget.launches(QuickActionRouter.parse);
}
