import 'dart:async';

import 'package:freelexity/screens/settings/summarization/summarization_settings_controller.dart';

class SlowController extends SummarizationSettingsController {
  SlowController(this.gate, {required super.modelStore});

  final Completer<void> gate;

  @override
  Future<void> load() async {
    await gate.future;
    await super.load();
  }
}
