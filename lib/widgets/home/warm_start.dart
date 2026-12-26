import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../services/llm/on_device/on_device_model_host.dart';
import '../../services/search/shared_search_state.dart';

class WarmStart extends StatefulWidget {
  final Widget child;

  const WarmStart({super.key, required this.child});

  @override
  State<WarmStart> createState() => _WarmStartState();
}

class _WarmStartState extends State<WarmStart> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
      ..addObserver(this)
      ..addPostFrameCallback((_) => sharedGoogleSearch.warmUp());
  }

  @override
  void didHaveMemoryPressure() {
    unawaited(OnDeviceModelHost.instance.unload());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
