import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/summarization/summarization_settings_controller.dart';
import 'package:freelexity/screens/settings/summarization/summarization_settings_screen.dart';
import 'package:freelexity/services/llm/local_server/local_server_provider.dart';
import 'package:freelexity/services/llm/on_device/storage/model_store.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import '../app/pump.dart';
import '../l10n/l10n.dart';

class SummarizationSettingsPage {
  final Directory dir = Directory.systemTemp.createTempSync('summarization');
  late final ModelStore modelStore = ModelStore(directory: () async => dir);
  late SummarizationSettingsController controller =
      SummarizationSettingsController(
        modelStore: modelStore,
        createServer: (settings) => LocalServerProvider(
          endpoint: settings.serverEndpoint,
          model: settings.serverModel,
          client: MockClient((request) async => _modelList(request)),
        ),
      );

  http.Response _modelList(http.Request request) => http.Response(
    jsonEncode({
      'models': [
        {'name': 'llama3.2:1b'},
        {'name': 'qwen2.5:0.5b'},
      ],
    }),
    request.url.path == '/api/tags' ? 200 : 404,
  );

  Future<void> show(WidgetTester tester, {Locale? locale}) async {
    final screen = SummarizationSettingsScreen(
      controller: controller,
      modelManagerBuilder: (_) => const Scaffold(body: Text('manager page')),
    );
    await tester.pumpWidget(
      locale == null
          ? MaterialApp(home: screen)
          : localizedApp(locale: locale, home: screen),
    );
    await pumpUntil(tester, () => controller.isLoaded);
    await tester.pump();
  }

  Future<void> testConnection(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(const Key('test-connection')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('test-connection')));
    await tester.pumpAndSettle();
  }

  void dispose() {
    controller.dispose();
    dir.deleteSync(recursive: true);
  }
}
