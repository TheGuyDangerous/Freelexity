import 'package:home_widget/home_widget.dart';

import 'quick_action_router.dart';

/// Where quick actions come from.
///
/// The app reads them from the home screen widgets; tests hand in a fake.
abstract interface class QuickActionSource {
  /// The action the app was launched with, if any, followed by one action
  /// for every widget tap while the app runs.
  Stream<QuickAction> launches();
}

/// Reads taps on the Android home screen widgets through `home_widget`.
///
/// The widgets launch the app with a [QuickActionRouter] URI; taps on URIs
/// the router does not know are skipped.
class HomeWidgetQuickActionSource implements QuickActionSource {
  const HomeWidgetQuickActionSource();

  @override
  Stream<QuickAction> launches() =>
      HomeWidget.launches(QuickActionRouter.parse);
}
