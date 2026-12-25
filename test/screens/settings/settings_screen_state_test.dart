import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/settings_screen.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:freelexity/widgets/settings/summarization_settings_tile.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _toastChannel = MethodChannel('PonnamKarthik/fluttertoast');

void main() {
  late List<String> toasts;

  setUp(() {
    toasts = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_toastChannel, (call) async {
      if (call.method == 'showToast') {
        toasts.add((call.arguments as Map)['msg'] as String);
      }
      return true;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_toastChannel, null);
  });

  /// Runs [body] while ignoring the "ListTile ink may be invisible" debug
  /// report that the existing settings rows (ListTiles in coloured
  /// Containers) raise; it is cosmetic and predates this test.
  Future<void> ignoringListTileInk(Future<void> Function() body) async {
    final original = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exceptionAsString().contains(
          'ListTile background color or ink splashes may be invisible')) {
        return;
      }
      original?.call(details);
    };
    try {
      await body();
    } finally {
      FlutterError.onError = original;
    }
  }

  Future<void> pumpSettings(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const MaterialApp(home: SettingsScreen()),
    ));
    await tester.pumpAndSettle();
  }

  /// Switches to Google search (so no Brave key is needed) and saves.
  Future<void> enableGoogleAndSave(WidgetTester tester) async {
    await tester.tap(find.text('Use Google Search'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save & Validate'));
    await tester.pumpAndSettle();
    // Let any timers started by the save (snack bars, toasts) run out.
    await tester.pump(const Duration(seconds: 10));
  }

  testWidgets('has a summarization section', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await ignoringListTileInk(() => pumpSettings(tester));

    expect(find.text('Summarization'), findsOneWidget);
    expect(find.byType(SummarizationSettingsTile), findsOneWidget);
  });

  testWidgets('saves without a Groq key when a local provider is chosen',
      (tester) async {
    SharedPreferences.setMockInitialValues(
        {LlmSettingsStore.providerKey: 'onDevice'});
    await ignoringListTileInk(() async {
      await pumpSettings(tester);
      await enableGoogleAndSave(tester);
    });

    expect(toasts, ['Settings validated and saved successfully']);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('useGoogleSearch'), isTrue);
  });

  testWidgets('still requires a Groq key for the Groq provider',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await ignoringListTileInk(() async {
      await pumpSettings(tester);
      await enableGoogleAndSave(tester);
    });

    expect(toasts, ['Groq API key is invalid']);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('useGoogleSearch'), isNull);
  });
}
