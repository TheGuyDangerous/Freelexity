import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/l10n/locale_provider.dart';
import 'package:freelexity/models/search_result.dart';
import 'package:freelexity/screens/settings/settings_screen.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:freelexity/widgets/settings/language_settings_tile.dart';
import 'package:freelexity/widgets/settings/summarization_settings_tile.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n.dart';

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

  /// The settings screen in an app wired like the real one, in [locale]
  /// (the test device's language when null).
  Future<void> pumpSettings(WidgetTester tester, {Locale? locale}) async {
    tester.view.physicalSize = const Size(1000, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider(locale)),
      ],
      child: Consumer<LocaleProvider>(
        builder: (context, locales, _) => MaterialApp(
          locale: locales.locale,
          localizationsDelegates: L10n.delegates,
          supportedLocales: L10n.supportedLocales,
          builder: L10n.sync,
          home: const SettingsScreen(),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  final braveKeyField = find.widgetWithText(TextField, 'Brave API Key');

  Set<SearchProviderType> selectedProvider(WidgetTester tester) => tester
      .widget<SegmentedButton<SearchProviderType>>(
          find.byKey(const Key('searchProviderPicker')))
      .selected;

  /// Switches to Google search (so no Brave key is needed) and saves.
  Future<void> enableGoogleAndSave(WidgetTester tester) async {
    await tester.tap(find.text('Google'));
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

  testWidgets('has a language section that switches the whole screen',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await ignoringListTileInk(() => pumpSettings(tester));
    expect(find.text('Language'), findsOneWidget);
    expect(find.byType(LanguageSettingsTile), findsOneWidget);

    await ignoringListTileInk(() async {
      await tester.tap(find.byKey(const Key('language-setting')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('language-fr')));
      await tester.pumpAndSettle();
    });

    expect(find.text('Langue'), findsOneWidget);
    expect(find.text('Language'), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(LocaleProvider.prefsKey), 'fr');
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
    expect(prefs.getString('searchProvider'), 'google');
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
    expect(prefs.getString('searchProvider'), isNull);
    expect(prefs.getBool('useGoogleSearch'), isNull);
  });

  testWidgets('existing useGoogleSearch users see Google selected',
      (tester) async {
    SharedPreferences.setMockInitialValues({'useGoogleSearch': true});
    await ignoringListTileInk(() async {
      await pumpSettings(tester);

      expect(selectedProvider(tester), {SearchProviderType.google});
      expect(braveKeyField, findsNothing);
      expect(find.byKey(const Key('googleSlowHint')), findsOneWidget);
      expect(find.text('Enable Image Search'), findsOneWidget);
    });
  });

  testWidgets('the Brave key field only shows while Brave is selected',
      (tester) async {
    SharedPreferences.setMockInitialValues({'braveApiKey': 'saved-key'});
    await ignoringListTileInk(() async {
      await pumpSettings(tester);

      expect(selectedProvider(tester), {SearchProviderType.brave});
      expect(braveKeyField, findsOneWidget);

      await tester.ensureVisible(find.text('Google'));
      await tester.tap(find.text('Google'));
      await tester.pump();

      expect(selectedProvider(tester), {SearchProviderType.google});
      expect(braveKeyField, findsNothing);
      expect(find.text('You have unsaved changes'), findsOneWidget);
      expect(find.textContaining('Switched to Google Search'), findsOneWidget);

      await tester.ensureVisible(find.text('Brave'));
      await tester.tap(find.text('Brave'));
      await tester.pump();

      expect(braveKeyField, findsOneWidget);
      expect(find.text('Switched to Brave Search. Save to apply.'),
          findsOneWidget);
    });
  });

  group('in other languages', () {
    for (final locale in translatedLocales) {
      testWidgets('fits a phone in ${locale.languageCode}', (tester) async {
        SharedPreferences.setMockInitialValues({});
        final strings = stringsFor(locale.languageCode);
        await ignoringListTileInk(() async {
          await pumpSettings(tester, locale: locale);
          // A 360 dp wide phone, tall enough to show every section.
          tester.view.physicalSize = const Size(1080, 12000);
          tester.view.devicePixelRatio = 3;
          await tester.pumpAndSettle();
        });

        expect(find.text(strings.settingsTitle), findsOneWidget);
        expect(find.text(strings.settingsApiKeysSection), findsOneWidget);
        expect(find.text(strings.settingsBraveApiKey), findsOneWidget);
        expect(find.text(strings.settingsSearchProvider), findsOneWidget);
        expect(find.text(strings.settingsIncognito), findsOneWidget);
        expect(find.text(strings.settingsWhisper), findsOneWidget);
        expect(find.text(strings.settingsDarkMode), findsOneWidget);
        expect(find.text(strings.settingsAmbiguityThreshold), findsOneWidget);
        expect(
            find.text(strings.settingsAboutApp('Freelexity')), findsOneWidget);
        expect(find.text('API Keys'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('validates and reports in Spanish', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await ignoringListTileInk(() async {
        await pumpSettings(tester, locale: const Locale('es'));
        await tester.tap(find.text('Google'));
        await tester.pumpAndSettle();
        expect(find.text('Tienes cambios sin guardar'), findsOneWidget);
        expect(find.text(stringsFor('es').settingsSwitchedToGoogle),
            findsOneWidget);
        await tester.tap(find.text('Validar y guardar'));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 10));
      });

      expect(toasts, ['La clave de API de Groq no es válida']);
    });

    testWidgets('explains Whisper in a Hindi dialog', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await ignoringListTileInk(() async {
        await pumpSettings(tester, locale: const Locale('hi'));
        final whisperRow = find.ancestor(
            of: find.text('OpenAI Whisper मॉडल इस्तेमाल करें'),
            matching: find.byType(SwitchListTile));
        await tester.tap(
            find.descendant(of: whisperRow, matching: find.byType(IconButton)));
        await tester.pumpAndSettle();
      });

      expect(find.text('OpenAI Whisper मॉडल'), findsOneWidget);
      expect(find.text(stringsFor('hi').settingsWhisperDialogBody),
          findsOneWidget);
      await tester.tap(find.text('बंद करें'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('says in Hindi that images come from either provider',
        (tester) async {
      SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
      final strings = stringsFor('hi');
      await ignoringListTileInk(() async {
        await pumpSettings(tester, locale: const Locale('hi'));
        final imageRow = find.ancestor(
            of: find.text(strings.settingsImageSearch),
            matching: find.byType(SwitchListTile));
        await tester.tap(
            find.descendant(of: imageRow, matching: find.byType(IconButton)));
        await tester.pumpAndSettle();
      });

      expect(find.text(strings.settingsImageSearchDialogBody), findsOneWidget);
      expect(find.textContaining('(Brave या Google)'), findsOneWidget);
    });

    testWidgets('writes the ambiguity threshold the French way',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await ignoringListTileInk(() async {
        await pumpSettings(tester, locale: const Locale('fr'));
        final slider = find.ancestor(
            of: find.text("Seuil d'ambiguïté"), matching: find.byType(Column));
        await tester.tap(find.descendant(
            of: slider.first, matching: find.byIcon(Iconsax.info_circle)));
        await tester.pumpAndSettle();
      });

      expect(find.textContaining('Un seuil de 1,0 détecte'), findsOneWidget);
      expect(find.textContaining('Un seuil de 0,0 revient'), findsOneWidget);
    });
  });
}
