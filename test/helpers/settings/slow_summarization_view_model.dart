import 'dart:async';

import 'package:freelexity/screens/settings/summarization/summarization_settings_view_model.dart';

class SlowViewModel extends SummarizationSettingsViewModel {
  SlowViewModel(this.gate, {required super.modelStore});

  final Completer<void> gate;

  @override
  Future<void> load() async {
    await gate.future;
    await super.load();
  }
}
