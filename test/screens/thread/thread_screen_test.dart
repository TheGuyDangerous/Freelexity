import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';
import 'package:freelexity/widgets/thread/thread_section_widget.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';
import 'package:freelexity/services/related_questions_service.dart';
import 'package:freelexity/services/search_service.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:freelexity/utils/ttl_cache.dart';
import 'package:freelexity/widgets/thread/image_section.dart';
import 'package:freelexity/widgets/thread/related_questions.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

import '../../helpers/l10n.dart';
import '../../helpers/plugin_mocks.dart';
import '../../helpers/pump.dart';

/// A Groq chat completion whose message is [message].
http.Response _groqReply(Map<String, dynamic> message) => http.Response(
  jsonEncode({
    'choices': [
      {'message': message},
    ],
  }),
  200,
);

/// Answers Groq with [groq] and the Brave image search with [braveImages],
/// as JSON.
MockClient _fakeApis({
  http.Response? groq,
  Object? braveImages,
  List<Uri>? requested,
}) {
  return MockClient((request) async {
    requested?.add(request.url);
    if (request.url.host == 'api.groq.com') {
      return groq ?? _groqReply({'content': ''});
    }
    if (request.url.path == '/res/v1/images/search') {
      return http.Response(
        jsonEncode(braveImages ?? {'results': <dynamic>[]}),
        200,
      );
    }
    return http.Response('', 404);
  });
}

void main() {
  late List<MethodCall> tts;

  setUp(() {
    // No API keys, so no related questions or images are fetched.
    SharedPreferences.setMockInitialValues({});
    tts = mockTtsChannel();
  });

  Future<void> pumpThread(
    WidgetTester tester,
    Locale locale, {
    List<dynamic>? savedSections,
    SearchService? searchService,
    RelatedQuestionsService? relatedQuestions,
  }) async {
    usePhoneSize(tester);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: localizedApp(
          locale: locale,
          home: ThreadScreen(
            query: 'jaguar',
            searchResults: const [
              {
                'title': 'Jaguar',
                'url': 'https://en.wikipedia.org/wiki/Jaguar',
              },
            ],
            summary: 'Jaguars are big cats.',
            savedSections: savedSections,
            searchService: searchService,
            relatedQuestionsService: relatedQuestions,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Shows the thread with both API keys set, answering Groq and Brave
  /// through [client].
  Future<void> pumpThreadWithKeys(WidgetTester tester, http.Client client) {
    SharedPreferences.setMockInitialValues({
      'groqApiKey': 'groq-key',
      'braveApiKey': 'brave-key',
    });
    final searchService = SearchService(
      httpClient: client,
      resultCache: TtlCache(ttl: const Duration(minutes: 10)),
      imageCache: TtlCache(ttl: const Duration(minutes: 10)),
    );
    return http.runWithClient(
      () =>
          pumpThread(tester, const Locale('en'), searchService: searchService),
      () => client,
    );
  }

  List<String>? relatedQuestions(WidgetTester tester) {
    final finder = find.byType(RelatedQuestions);
    if (finder.evaluate().isEmpty) return null;
    return tester.widget<RelatedQuestions>(finder).questions;
  }

  List<Map<String, String?>>? images(WidgetTester tester) {
    final finder = find.byType(ImageSection);
    if (finder.evaluate().isEmpty) return null;
    return tester.widget<ImageSection>(finder).images;
  }

  for (final locale in translatedLocales) {
    testWidgets('shows the thread in ${locale.languageCode}', (tester) async {
      final strings = stringsFor(locale.languageCode);
      await pumpThread(tester, locale);

      expect(find.text(strings.threadTitle), findsOneWidget);
      expect(find.text(strings.threadAnswer), findsOneWidget);
      expect(find.text(strings.threadSources), findsOneWidget);
      expect(find.text(strings.threadFollowUpHint), findsOneWidget);
      expect(find.text('Answer'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('says in the app language when the thread cannot be saved', (
    tester,
  ) async {
    // The documents folder cannot be found, so saving fails.
    const pathProvider = MethodChannel('plugins.flutter.io/path_provider');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      pathProvider,
      (call) async => throw PlatformException(code: 'unavailable'),
    );
    addTearDown(() => messenger.setMockMethodCallHandler(pathProvider, null));
    await pumpThread(tester, const Locale('hi'));

    await tester.tap(find.byIcon(Iconsax.document_download));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('थ्रेड सहेजा नहीं जा सका'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('reads the answer in the app language', (tester) async {
    await pumpThread(tester, const Locale('es'));

    expect(
      tts.where((call) => call.method == 'setLanguage').map((c) => c.arguments),
      ['es-ES'],
    );
  });

  testWidgets('lists follow-up questions from a local model without Groq', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'localServer',
    });
    final local = _LocalModel(
      '1. How fast can a jaguar run?\n'
      '2. Where do jaguars live?',
    );

    await pumpThread(
      tester,
      const Locale('en'),
      relatedQuestions: RelatedQuestionsService(
        createProvider: (_) async => local,
      ),
    );

    expect(relatedQuestions(tester), [
      'How fast can a jaguar run?',
      'Where do jaguars live?',
    ]);
    expect(local.users.single, contains('Summary: Jaguars are big cats.'));
  });

  group('with API keys', () {
    testWidgets('lists the follow-up questions Groq suggests', (tester) async {
      await pumpThreadWithKeys(
        tester,
        _fakeApis(
          groq: _groqReply({
            'role': 'assistant',
            'content':
                '1. How fast can a jaguar run?\n\n2. Where do jaguars live?',
          }),
        ),
      );

      expect(relatedQuestions(tester), [
        'How fast can a jaguar run?',
        'Where do jaguars live?',
      ]);
    });

    testWidgets('lists no follow-up questions when Groq sends no text', (
      tester,
    ) async {
      for (final reply in [
        _groqReply({'role': 'assistant'}),
        http.Response(jsonEncode({'choices': <dynamic>[]}), 200),
        http.Response('not json', 200),
      ]) {
        await pumpThreadWithKeys(tester, _fakeApis(groq: reply));

        expect(relatedQuestions(tester), isNull, reason: reply.body);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('shows the images Brave finds, skipping those without a URL', (
      tester,
    ) async {
      await pumpThreadWithKeys(
        tester,
        _fakeApis(
          braveImages: {
            'results': [
              {
                'thumbnail': {'src': 'https://img.example/jaguar.jpg'},
                'source': 'img.example',
                'favicon': 'https://img.example/favicon.ico',
              },
              {
                'thumbnail': {'src': ''},
                'source': 'empty.example',
              },
              {'thumbnail': <String, dynamic>{}, 'source': 'none.example'},
              {
                'thumbnail': {'src': 'https://cats.example/jaguar.png'},
              },
            ],
          },
        ),
      );

      expect(images(tester), [
        {
          'url': 'https://img.example/jaguar.jpg',
          'websiteName': 'img.example',
          'favicon': 'https://img.example/favicon.ico',
        },
        {
          'url': 'https://cats.example/jaguar.png',
          'websiteName': null,
          'favicon': null,
        },
      ]);
    });

    testWidgets('shows no images when the Brave reply cannot be read', (
      tester,
    ) async {
      for (final reply in <Object?>[
        {'results': 'none'},
        {
          'results': [
            {'source': 'no-thumbnail.example'},
          ],
        },
        ['not', 'an', 'object'],
      ]) {
        final requested = <Uri>[];
        await pumpThreadWithKeys(
          tester,
          _fakeApis(braveImages: reply, requested: requested),
        );

        expect(
          requested.map((url) => url.path),
          contains('/res/v1/images/search'),
        );
        expect(images(tester), isEmpty, reason: '$reply');
        await tester.pumpWidget(const SizedBox());
      }
    });
  });

  testWidgets('shows every saved section with its questions and images', (
    tester,
  ) async {
    await pumpThread(
      tester,
      const Locale('en'),
      savedSections: [
        {
          'query': 'jaguar',
          'summary': 'Jaguars are big cats.',
          'searchResults': [
            {'title': 'Jaguar', 'url': 'https://en.wikipedia.org/wiki/Jaguar'},
          ],
          'relatedQuestions': ['How fast can a jaguar run?'],
          'images': [
            {
              'url': 'https://img.example/jaguar.jpg',
              'websiteName': 'img.example',
              'favicon': null,
            },
          ],
        },
        {'query': 'How fast can a jaguar run?', 'summary': 'About 80 km/h.'},
      ],
    );

    expect(find.text('jaguar'), findsOneWidget);
    expect(relatedQuestions(tester), ['How fast can a jaguar run?']);
    expect(images(tester), [
      {
        'url': 'https://img.example/jaguar.jpg',
        'websiteName': 'img.example',
        'favicon': null,
      },
    ]);

    // The second section is below the screen, but already built.
    final sections = tester
        .widgetList<ThreadSectionWidget>(
          find.byType(ThreadSectionWidget, skipOffstage: false),
        )
        .map((widget) => widget.section);
    expect(sections, hasLength(2));
    expect(sections.last.query, 'How fast can a jaguar run?');
    expect(sections.last.summary, 'About 80 km/h.');
    expect(sections.last.searchResults, isNull);
  });

  testWidgets('saves the thread to a file and moves it out of the history', (
    tester,
  ) async {
    final dir = (await tester.runAsync(
      () => Directory.systemTemp.createTemp('thread_test'),
    ))!;
    addTearDown(() => dir.deleteSync(recursive: true));
    mockDocumentsFolder(dir.path);
    SharedPreferences.setMockInitialValues({
      'search_history': [
        jsonEncode({'query': 'jaguar', 'timestamp': '2024-12-01T08:00:00.000'}),
        jsonEncode({'query': 'puma', 'timestamp': '2024-12-02T08:00:00.000'}),
      ],
      'saved_threads': [
        jsonEncode({'query': 'jaguar', 'path': '/old/thread.json'}),
      ],
    });
    await pumpThread(tester, const Locale('en'));

    await tester.tap(find.byIcon(Iconsax.document_download));
    await pumpUntil(
      tester,
      () => find.text('Thread saved successfully').evaluate().isNotEmpty,
    );

    final prefs = await SharedPreferences.getInstance();
    final saved = prefs
        .getStringList('saved_threads')!
        .map((item) => jsonDecode(item) as Map<String, dynamic>)
        .toList();
    expect(saved, hasLength(1));
    expect(saved.single['query'], 'jaguar');
    expect(saved.single['isSaved'], isTrue);
    final history = prefs
        .getStringList('search_history')!
        .map((item) => (jsonDecode(item) as Map<String, dynamic>)['query'])
        .toList();
    expect(history, ['puma']);
    final file = File('${dir.path}/${saved.single['path']}');
    final thread = jsonDecode(
      (await tester.runAsync(file.readAsString))!,
    ) as Map<String, dynamic>;
    expect(thread['query'], 'jaguar');
    expect(thread['summary'], 'Jaguars are big cats.');
    expect(
      (thread['sections'] as List<dynamic>).single,
      containsPair('query', 'jaguar'),
    );
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('saving the thread keeps what the assistant saved meanwhile', (
    tester,
  ) async {
    final dir = (await tester.runAsync(
      () => Directory.systemTemp.createTemp('thread_test'),
    ))!;
    addTearDown(() => dir.deleteSync(recursive: true));
    mockDocumentsFolder(dir.path);
    SharedPreferences.setMockInitialValues({
      'search_history': [
        jsonEncode({'query': 'puma', 'timestamp': '2024-12-02T08:00:00.000'}),
      ],
    });
    await pumpThread(tester, const Locale('en'));
    final history = (await SharedPreferences.getInstance()).getStringList(
      'search_history',
    )!;
    await tester.runAsync(
      () => SharedPreferencesStorePlatform.instance.setValue(
        'StringList',
        'flutter.search_history',
        [
          jsonEncode({
            'query': 'asked the assistant',
            'timestamp': '2024-12-03T08:00:00.000',
          }),
          ...history,
        ],
      ),
    );

    await tester.tap(find.byIcon(Iconsax.document_download));
    await pumpUntil(
      tester,
      () => find.text('Thread saved successfully').evaluate().isNotEmpty,
    );

    final queries = (await SharedPreferences.getInstance())
        .getStringList('search_history')!
        .map((item) => (jsonDecode(item) as Map<String, dynamic>)['query'])
        .toList();
    expect(queries, ['asked the assistant', 'puma']);
    await tester.pump(const Duration(seconds: 5));
  });
}

/// A local server or on-device model that answers every prompt the same.
class _LocalModel implements SummarizationProvider {
  _LocalModel(this.reply);

  final String reply;
  final List<String> users = [];

  @override
  String get id => 'server:test';

  @override
  String get displayName => 'Local server';

  @override
  Future<String> summarize({required String content, required String query}) =>
      throw UnimplementedError();

  @override
  Future<String> complete({
    required String system,
    required String user,
    int maxTokens = 350,
    double temperature = 0.7,
  }) async {
    users.add(user);
    return reply;
  }
}
