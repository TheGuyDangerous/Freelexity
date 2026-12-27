import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/models/model_manager_controller.dart';
import 'package:freelexity/screens/settings/models/model_manager_screen.dart';
import 'package:freelexity/screens/settings/summarization/summarization_settings_screen.dart';
import 'package:freelexity/services/llm/on_device/catalog/model_catalog.dart';
import 'package:freelexity/services/llm/on_device/storage/model_store.dart';
import 'package:material_ui/material_ui.dart';

import '../stage.dart';

Future<void> showAnswerSettings(Stage stage) async {
  await stage.open(const SummarizationSettingsScreen());
  for (final provider in ['claude', 'onDevice', 'localServer']) {
    await stage.tap(find.byKey(Key('provider-$provider')));
    await stage.picture('answers_$provider');
  }
}

Future<void> showModels(Stage stage) async {
  final folder = Directory.systemTemp.createTempSync('models');
  for (final name in [curatedModels.first.fileName, 'my-model.gguf']) {
    File('${folder.path}/$name').writeAsBytesSync(List.filled(4096, 1));
  }
  final controller = ModelManagerController(
    store: ModelStore(directory: () async => folder),
  );
  await stage.open(ModelManagerScreen(controller: controller));
  await stage.picture('models');
  await stage.tester.drag(find.byType(ListView), const Offset(0, -9000));
  await stage.rest();
  await stage.picture('models_end');
}
