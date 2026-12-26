import 'dart:convert';
import 'dart:io';

import 'package:freelexity/screens/settings/summarization/summarization_settings_controller.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/local_server/local_server_provider.dart';
import 'package:freelexity/services/llm/on_device/storage/model_store.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class SummarizationControllerSetup {
  final Directory dir = Directory.systemTemp.createTempSync('summarization_vm');
  late final ModelStore modelStore = ModelStore(directory: () async => dir);
  final List<LlmSettings> tested = [];

  SummarizationSettingsController createController() =>
      SummarizationSettingsController(
        modelStore: modelStore,
        createServer: (settings) {
          tested.add(settings);
          return LocalServerProvider(
            endpoint: settings.serverEndpoint,
            model: settings.serverModel,
            client: MockClient((_) async => _modelList),
          );
        },
      );

  http.Response get _modelList => http.Response(
    jsonEncode({
      'data': [
        {'id': 'llama3.2:1b'},
        {'id': 'phi3:mini'},
      ],
    }),
    200,
  );

  void deleteFiles() => dir.deleteSync(recursive: true);
}
