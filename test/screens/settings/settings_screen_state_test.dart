import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/l10n/locale_provider.dart';
import 'package:freelexity/models/search_result.dart';
import 'package:freelexity/screens/settings/assistant_settings_screen.dart';
import 'package:freelexity/screens/settings/settings_screen.dart';
import 'package:freelexity/services/groq_api_service.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/search_service.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:freelexity/widgets/settings/language_settings_tile.dart';
import 'package:freelexity/widgets/settings/summarization_settings_tile.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n.dart';
import '../../helpers/pump.dart';

void main() {
  /// The settings screen in an app wired like the real one, in [locale]
  /// (the test device's language when null).
  Future<void> pumpSettings(
    WidgetTester tester, {
    Locale? locale,
    Widget screen = const SettingsScreen(),
  }) async {
    tester.view.physicalSize = const Size(1000, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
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
            home: screen,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final braveKeyField = find.widgetWithText(TextField, 'Brave API Key');

  Set<SearchProviderType> selectedProvider(WidgetTester tester) => tester
      .widget<SegmentedButton<SearchProviderType>>(
        find.byKey(const Key('searchProviderPicker')),
      )
      .selected;

  /// The texts of the snack bars on screen.
  List<String?> messages(WidgetTester tester) => tester
      .widgetList<Text>(
        find.descendant(of: find.byType(SnackBar), matching: find.byType(Text)),
      )
      .map((text) => text.data)
      .toList();

  /// Switches to Google search (so no Brave key is needed) and saves.
  Future<void> enableGoogleAndSave(WidgetTester tester) async {
    await tester.tap(find.text('Google'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save & Validate'));
    await tester.pumpAndSettle();
  }

  testWidgets('no tile hides its tap ripple', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await pumpSettings(tester);

    expect(tester.takeException(), isNull);
  });

  testWidgets('has a summarization section', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await ignoringListTileInk(() => pumpSettings(tester));

    expect(find.text('Summarization'), findsOneWidget);
    expect(find.byType(SummarizationSettingsTile), findsOneWidget);
  });

  testWidgets('has a language section that switches the whole screen', (
    tester,
  ) async {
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

  testWidgets('leads to the voice assistant page on Android', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await ignoringListTileInk(() async {
      await pumpSettings(tester);

      expect(find.text('Voice assistant'), findsOneWidget);
      await tester.tap(find.text('Freelexity as your assistant'));
      await tester.pumpAndSettle();
    });

    expect(find.byType(AssistantSettingsScreen), findsOneWidget);
    expect(find.text('Set as digital assistant'), findsOneWidget);
  });

  testWidgets('has no voice assistant section on iOS', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await ignoringListTileInk(() => pumpSettings(tester));

    expect(find.text('Freelexity as your assistant'), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('saves without a Groq key when a local provider is chosen', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'onDevice',
    });
    await ignoringListTileInk(() async {
      await pumpSettings(tester);
      await enableGoogleAndSave(tester);
    });

    expect(messages(tester), ['Settings validated and saved successfully']);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('searchProvider'), 'google');
    expect(prefs.getBool('useGoogleSearch'), isTrue);
  });

  testWidgets('still requires a Groq key for the Groq provider', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await ignoringListTileInk(() async {
      await pumpSettings(tester);
      await enableGoogleAndSave(tester);
    });

    expect(messages(tester), ['Groq API key is invalid']);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('searchProvider'), isNull);
    expect(prefs.getBool('useGoogleSearch'), isNull);
  });

  testWidgets('existing useGoogleSearch users see Google selected', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'useGoogleSearch': true});
    await ignoringListTileInk(() async {
      await pumpSettings(tester);

      expect(selectedProvider(tester), {SearchProviderType.google});
      expect(braveKeyField, findsNothing);
      expect(find.byKey(const Key('googleSlowHint')), findsOneWidget);
      expect(find.text('Enable Image Search'), findsOneWidget);
    });
  });

  testWidgets('the Brave key field only shows while Brave is selected', (
    tester,
  ) async {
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
      expect(
        find.text('Switched to Brave Search. Save to apply.'),
        findsOneWidget,
      );
    });
  });

  testWidgets('saves a copied key without the spaces around it', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'onDevice',
    });
    await ignoringListTileInk(
      () => http.runWithClient(() async {
        await pumpSettings(tester);
        await tester.enterText(find.byType(TextField).last, ' gsk_copied ');
        await enableGoogleAndSave(tester);
      }, () => MockClient((_) async => http.Response('{}', 200))),
    );

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('groqApiKey'), 'gsk_copied');
  });

  group('Save & Validate with Brave', () {
    late _KeyChecker keys;

    setUp(() => keys = _KeyChecker());

    Widget screen() =>
        SettingsScreen(searchService: keys.search, groqApiService: keys.groq);

    Future<void> enterKeysAndSave(
      WidgetTester tester,
      String brave,
      String groq,
    ) async {
      await tester.enterText(braveKeyField, brave);
      await tester.enterText(
        find.widgetWithText(TextField, 'Groq API Key'),
        groq,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save & Validate'));
      await tester.pumpAndSettle();
    }

    testWidgets('checks both keys and saves them when they work', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      await ignoringListTileInk(() async {
        await pumpSettings(tester, screen: screen());
        await enterKeysAndSave(tester, ' BSA-good ', 'gsk_good');
      });

      expect(keys.braveChecked, ['BSA-good'], reason: 'without the spaces');
      expect(keys.groqChecked, ['gsk_good']);
      expect(messages(tester), ['Settings validated and saved successfully']);
      expect(find.text('You have unsaved changes'), findsNothing);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('braveApiKey'), 'BSA-good');
      expect(prefs.getString('groqApiKey'), 'gsk_good');
      expect(prefs.getString('searchProvider'), 'brave');
    });

    testWidgets('keeps a rejected Brave key unsaved and says so', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      keys.goodBraveKey = 'something else';
      await ignoringListTileInk(() async {
        await pumpSettings(tester, screen: screen());
        await enterKeysAndSave(tester, 'BSA-expired', 'gsk_good');
      });

      expect(keys.braveChecked, ['BSA-expired']);
      expect(messages(tester), ['One or more API keys are invalid']);
      expect(find.text('You have unsaved changes'), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('braveApiKey'), isNull);
    });

    testWidgets('needs the Brave key even with a local summarizer', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        LlmSettingsStore.providerKey: 'localServer',
      });
      keys.goodBraveKey = 'something else';
      await ignoringListTileInk(() async {
        await pumpSettings(tester, screen: screen());
        await enterKeysAndSave(tester, 'BSA-expired', '');
      });

      expect(keys.groqChecked, isEmpty, reason: 'no Groq key to check');
      expect(messages(tester), ['One or more API keys are invalid']);
    });

    testWidgets('reports a key check that fails to run', (tester) async {
      SharedPreferences.setMockInitialValues({});
      keys.braveError = Exception('offline');
      await ignoringListTileInk(() async {
        await pumpSettings(tester, screen: screen());
        await enterKeysAndSave(tester, 'BSA-good', 'gsk_good');
      });

      expect(messages(tester).single, contains('offline'));
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('braveApiKey'), isNull);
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
          find.text(strings.settingsAboutApp('Freelexity')),
          findsOneWidget,
        );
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
        expect(
          find.text(stringsFor('es').settingsSwitchedToGoogle),
          findsOneWidget,
        );
        await tester.tap(find.text('Validar y guardar'));
        await tester.pumpAndSettle();
      });

      expect(messages(tester), ['La clave de API de Groq no es válida']);
    });

    testWidgets('explains Whisper in a Hindi dialog', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await ignoringListTileInk(() async {
        await pumpSettings(tester, locale: const Locale('hi'));
        final whisperRow = find.ancestor(
          of: find.text('OpenAI Whisper मॉडल इस्तेमाल करें'),
          matching: find.byType(SwitchListTile),
        );
        await tester.tap(
          find.descendant(of: whisperRow, matching: find.byType(IconButton)),
        );
        await tester.pumpAndSettle();
      });

      expect(find.text('OpenAI Whisper मॉडल'), findsOneWidget);
      expect(
        find.text(stringsFor('hi').settingsWhisperDialogBody),
        findsOneWidget,
      );
      await tester.tap(find.text('बंद करें'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('says in Hindi that images come from either provider', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
      final strings = stringsFor('hi');
      await ignoringListTileInk(() async {
        await pumpSettings(tester, locale: const Locale('hi'));
        final imageRow = find.ancestor(
          of: find.text(strings.settingsImageSearch),
          matching: find.byType(SwitchListTile),
        );
        await tester.tap(
          find.descendant(of: imageRow, matching: find.byType(IconButton)),
        );
        await tester.pumpAndSettle();
      });

      expect(find.text(strings.settingsImageSearchDialogBody), findsOneWidget);
      expect(find.textContaining('(Brave या Google)'), findsOneWidget);
    });

    testWidgets('writes the ambiguity threshold the French way', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      await ignoringListTileInk(() async {
        await pumpSettings(tester, locale: const Locale('fr'));
        final slider = find.ancestor(
          of: find.text("Seuil d'ambiguïté"),
          matching: find.byType(Column),
        );
        await tester.tap(
          find.descendant(
            of: slider.first,
            matching: find.byIcon(Iconsax.info_circle),
          ),
        );
        await tester.pumpAndSettle();
      });

      expect(find.textContaining('Un seuil de 1,0 détecte'), findsOneWidget);
      expect(find.textContaining('Un seuil de 0,0 revient'), findsOneWidget);
    });
  });
}

/// Answers the Brave and Groq key checks of "Save & Validate".
class _KeyChecker {
  String goodBraveKey = 'BSA-good';
  String goodGroqKey = 'gsk_good';
  Object? braveError;
  final List<String> braveChecked = [];
  final List<String> groqChecked = [];

  late final SearchService search = _FakeSearch(this);
  late final GroqApiService groq = _FakeGroq(this);
}

class _FakeSearch extends Fake implements SearchService {
  _FakeSearch(this.keys);

  final _KeyChecker keys;

  @override
  Future<bool> validateBraveApiKey(String apiKey) async {
    keys.braveChecked.add(apiKey);
    if (keys.braveError case final error?) throw error;
    return apiKey == keys.goodBraveKey;
  }
}

class _FakeGroq extends Fake implements GroqApiService {
  _FakeGroq(this.keys);

  final _KeyChecker keys;

  @override
  Future<bool> validateApiKey(String apiKey) async {
    keys.groqChecked.add(apiKey);
    return apiKey == keys.goodGroqKey;
  }
}
