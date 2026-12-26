import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/summarization_settings_screen.dart';
import 'package:freelexity/screens/settings/summarization_settings_view_model.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/local_server_provider.dart';
import 'package:freelexity/services/llm/on_device/model_store.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n.dart';
import '../../helpers/model_manager_fakes.dart';
import '../../helpers/pump.dart';

/// Holds [load] back until [gate] completes.
class _SlowViewModel extends SummarizationSettingsViewModel {
  _SlowViewModel(this.gate, {required super.modelStore});

  final Completer<void> gate;

  @override
  Future<void> load() async {
    await gate.future;
    await super.load();
  }
}

void main() {
  late Directory dir;
  late SummarizationSettingsViewModel vm;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    dir = Directory.systemTemp.createTempSync('summarization_screen_test');
    vm = SummarizationSettingsViewModel(
      modelStore: ModelStore(directory: () async => dir),
      createServer: (settings) => LocalServerProvider(
        endpoint: settings.serverEndpoint,
        model: settings.serverModel,
        client: MockClient(
          (request) async => http.Response(
            jsonEncode({
              'models': [
                {'name': 'llama3.2:1b'},
                {'name': 'qwen2.5:0.5b'},
              ],
            }),
            request.url.path == '/api/tags' ? 200 : 404,
          ),
        ),
      ),
    );
  });

  tearDown(() {
    vm.dispose();
    dir.deleteSync(recursive: true);
  });

  Future<void> pumpScreen(WidgetTester tester, {Locale? locale}) async {
    final screen = SummarizationSettingsScreen(
      viewModel: vm,
      modelManagerBuilder: (_) => const Scaffold(body: Text('manager page')),
    );
    await tester.pumpWidget(
      locale == null
          ? MaterialApp(home: screen)
          : localizedApp(locale: locale, home: screen),
    );
    await pumpUntil(tester, () => vm.isLoaded);
    await tester.pump();
  }

  testWidgets('offers the three providers with Groq chosen by default', (
    tester,
  ) async {
    await pumpScreen(tester);

    expect(find.text('Groq (cloud)'), findsOneWidget);
    expect(find.text('Local server'), findsOneWidget);
    expect(find.text('On this device'), findsOneWidget);
    final groq = tester.widget<ListTile>(
      find.byKey(const Key('provider-groq')),
    );
    expect(groq.selected, isTrue);
    expect(find.byKey(const Key('server-endpoint')), findsNothing);
    expect(find.byKey(const Key('manage-models')), findsNothing);
  });

  testWidgets('sets up and tests a local server', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.byKey(const Key('provider-localServer')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('server-endpoint')),
      'http://192.168.1.5:11434',
    );
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('test-connection')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('test-connection')));
    await tester.pumpAndSettle();

    expect(
      find.text('Connected to http://192.168.1.5:11434 (2 models available).'),
      findsOneWidget,
    );
    final modelField = tester.widget<TextField>(
      find.byKey(const Key('server-model')),
    );
    expect(modelField.controller!.text, 'llama3.2:1b');

    await tester.tap(find.byKey(const Key('server-model-picker')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('qwen2.5:0.5b').last);
    await tester.pumpAndSettle();

    final saved = await LlmSettingsStore().load();
    expect(saved.provider, SummarizationProviderType.localServer);
    expect(saved.serverEndpoint, 'http://192.168.1.5:11434');
    expect(saved.serverModel, 'qwen2.5:0.5b');
  });

  testWidgets('shows a failed connection test', (tester) async {
    await pumpScreen(tester);
    await tester.tap(find.byKey(const Key('provider-localServer')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('test-connection')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('test-connection')));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Enter the local server address'),
      findsOneWidget,
    );
  });

  testWidgets('on-device mode shows the model and opens the manager', (
    tester,
  ) async {
    File('${dir.path}/mine.gguf').writeAsBytesSync(fakeGgufBytes);
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'onDevice',
      LlmSettingsStore.onDeviceModelKey: 'mine.gguf',
    });
    await pumpScreen(tester);

    expect(find.text('mine.gguf'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('manage-models')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('manage-models')));
    await tester.pumpAndSettle();
    expect(find.text('manager page'), findsOneWidget);
  });

  testWidgets('on-device mode without a model says so', (tester) async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'onDevice',
    });
    await pumpScreen(tester);

    expect(find.text('No model selected'), findsOneWidget);
  });

  testWidgets('a 32-bit phone is told it cannot run on-device models', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'onDevice',
    });
    vm.dispose();
    vm = SummarizationSettingsViewModel(
      modelStore: ModelStore(directory: () async => dir),
      onDeviceSupported: false,
    );
    await pumpScreen(tester, locale: const Locale('es'));

    expect(find.byKey(const Key('on-device-unsupported')), findsOneWidget);
    expect(find.text(stringsFor('es').onDeviceUnsupportedCpu), findsOneWidget);
    expect(find.byKey(const Key('manage-models')), findsNothing);
  });

  testWidgets('closing the screen before the settings load is safe', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.serverEndpointKey: 'http://192.168.1.5:11434',
    });
    final gate = Completer<void>();
    final slow = _SlowViewModel(
      gate,
      modelStore: ModelStore(directory: () async => dir),
    );
    addTearDown(slow.dispose);
    await tester.pumpWidget(
      MaterialApp(home: SummarizationSettingsScreen(viewModel: slow)),
    );

    await tester.pumpWidget(const SizedBox());
    gate.complete();
    await tester.pump();

    expect(slow.isLoaded, isTrue);
    expect(tester.takeException(), isNull);
  });

  group('in other languages', () {
    for (final locale in translatedLocales) {
      testWidgets('explains every provider in ${locale.languageCode}', (
        tester,
      ) async {
        usePhoneSize(tester);
        final strings = stringsFor(locale.languageCode);
        await pumpScreen(tester, locale: locale);

        expect(find.text(strings.summarizationTitle), findsOneWidget);
        expect(find.text(strings.summarizationProviderGroq), findsOneWidget);
        expect(
          find.text(strings.summarizationProviderOnDeviceDescription),
          findsOneWidget,
        );
        expect(find.text('Groq (cloud)'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('sets up the local server in French', (tester) async {
      await pumpScreen(tester, locale: const Locale('fr'));
      await tester.tap(find.byKey(const Key('provider-localServer')));
      await tester.pumpAndSettle();

      expect(find.text('Adresse du serveur'), findsOneWidget);
      expect(find.text('Clé d\'API (facultative)'), findsOneWidget);
      expect(
        find.text(stringsFor('fr').summarizationServerHelp),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const Key('server-endpoint')),
        'http://192.168.1.5:11434',
      );
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('test-connection')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('test-connection')));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Connecté à http://192.168.1.5:11434 (2 modèles disponibles).',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('says no model is chosen in Hindi', (tester) async {
      await pumpScreen(tester, locale: const Locale('hi'));
      await tester.tap(find.byKey(const Key('provider-onDevice')));
      await tester.pump();

      expect(find.text('कोई मॉडल नहीं चुना गया'), findsOneWidget);
      expect(find.text('मॉडल मैनेज करें'), findsOneWidget);
    });
  });
}
