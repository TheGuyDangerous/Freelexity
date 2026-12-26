import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../services/quick_actions/home_widget_sync.dart';

/// Keeps the Android home screen widgets in the app's theme and language.
///
/// Sits in `MaterialApp.builder`, below the app's theme and localizations,
/// and hands every change of either to [HomeWidgetSync], which redraws the
/// widgets. That is also what keeps the widgets up to date: they have no
/// update period of their own.
class HomeWidgetSyncer extends StatefulWidget {
  const HomeWidgetSyncer({
    super.key,
    required this.child,
    this.sync,
    this.enabled,
  });

  final Widget child;

  /// Only tests pass one.
  final HomeWidgetSync? sync;

  /// Whether there are widgets to keep in step: on Android by default.
  final bool? enabled;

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
