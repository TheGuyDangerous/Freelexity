import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../services/quick_actions/home_widget_look.dart';
import '../../services/quick_actions/home_widget_sync.dart';

class HomeWidgetSyncer extends StatefulWidget {
  final Widget child;
  final HomeWidgetSync? sync;
  final bool? enabled;

  const HomeWidgetSyncer({
    super.key,
    required this.child,
    this.sync,
    this.enabled,
  });

  @override
  State<HomeWidgetSyncer> createState() => _HomeWidgetSyncerState();
}

class _HomeWidgetSyncerState extends State<HomeWidgetSyncer> {
  late final HomeWidgetSync _sync = widget.sync ?? HomeWidgetSync();

  bool get _enabled =>
      widget.enabled ?? defaultTargetPlatform == TargetPlatform.android;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_enabled) return;
    unawaited(
      _sync.apply(HomeWidgetLook.from(Theme.of(context), context.l10n)),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
