import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/image_picker_service.dart';
import 'package:freelexity/services/image_search_service.dart';
import 'package:freelexity/services/quick_actions/quick_action_router.dart';
import 'package:freelexity/widgets/quick_actions/quick_action_host.dart';
import 'package:freelexity/widgets/quick_actions/quick_action_listener.dart';
import 'package:http/http.dart' as http;

import '../../helpers/l10n.dart';
import 'fakes.dart';

final _en = stringsFor('en');

void main() {
  late FakeQuickActionSource source;
  late FocusNode focusNode;
  late List<String> voiceStarts;
  late List<String> queries;

  setUp(() {
    source = FakeQuickActionSource();
    focusNode = FocusNode();
    voiceStarts = [];
    queries = [];
  });

  tearDown(() => focusNode.dispose());

  /// A search screen in miniature: a search field and a listener wired the
  /// way SearchScreen wires it.
  Future<void> pumpSearch(
    WidgetTester tester, {
    required ImageSearchService imageSearch,
    Locale? locale,
  }) async {
    await tester.pumpWidget(
      localizedApp(
        locale: locale ?? const Locale('en'),
        home: QuickActionHost(
          source: source,
          imageSearch: imageSearch,
          child: Scaffold(
            body: QuickActionListener(
              onFocusSearch: focusNode.requestFocus,
              onStartVoice: () => voiceStarts.add('voice'),
              onQuery: queries.add,
              child: TextField(focusNode: focusNode),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> send(WidgetTester tester, QuickAction action) async {
    source.send(action);
    await tester.pump();
    await tester.pump();
    await tester.pump();
  }

  /// Lets the snack bar run out so no timer is left behind.
  Future<void> dismissSnackBars(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('searches for a photo Android kept while the app was stopped', (
    tester,
  ) async {
    final picker = FakeImagePicker()..lost = testPhoto;
    await pumpSearch(
      tester,
      imageSearch: fakeImageSearch(
        picker: picker,
        groq: fakeGroq(query: 'Golden Gate Bridge'),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(queries, ['Golden Gate Bridge']);
    expect(picker.sources, isEmpty, reason: 'no camera is opened again');
    await dismissSnackBars(tester);
  });

  testWidgets('looks for a kept photo once', (tester) async {
    final picker = FakeImagePicker();
    await pumpSearch(tester, imageSearch: fakeImageSearch(picker: picker));
    await tester.pump();
    await send(tester, QuickAction.voice);

    expect(picker.lostReads, 1);
    expect(queries, isEmpty);
  });

  testWidgets('focuses the search field for the search action', (tester) async {
    await pumpSearch(tester, imageSearch: fakeImageSearch());
    expect(focusNode.hasFocus, isFalse);

    await send(tester, QuickAction.search);

    expect(focusNode.hasFocus, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
    expect(voiceStarts, isEmpty);
  });

  testWidgets('starts voice input for the voice action', (tester) async {
    await pumpSearch(tester, imageSearch: fakeImageSearch());

    await send(tester, QuickAction.voice);

    expect(voiceStarts, ['voice']);
    expect(focusNode.hasFocus, isFalse);
  });

  testWidgets('turns a camera photo into a search', (tester) async {
    final picker = FakeImagePicker(image: testPhoto);
    final groqAnswer = Completer<void>();
    final requests = <http.Request>[];
    await pumpSearch(
      tester,
      imageSearch: fakeImageSearch(
        picker: picker,
        groq: fakeGroq(
          query: '"Golden Gate Bridge history"',
          hold: groqAnswer.future,
          requests: requests,
        ),
      ),
    );

    await send(tester, QuickAction.camera);

    expect(picker.sources, [ImagePickSource.camera]);
    expect(find.text(_en.photoSearchReading), findsOneWidget);
    expect(queries, isEmpty);

    groqAnswer.complete();
    await tester.pump();
    await tester.pump();

    expect(queries, ['Golden Gate Bridge history']);
    final body = jsonDecode(requests.single.body) as Map<String, dynamic>;
    final messages = (body['messages'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    final content = (messages[0]['content'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    expect(
      (content[1]['image_url'] as Map<String, dynamic>)['url'],
      startsWith('data:image/jpeg;base64,'),
    );
    await tester.pumpAndSettle();
    expect(find.text(_en.photoSearchReading), findsNothing);
  });

  testWidgets('searches with a photo from the gallery', (tester) async {
    final picker = FakeImagePicker(image: testPhoto);
    await pumpSearch(
      tester,
      imageSearch: fakeImageSearch(
        picker: picker,
        groq: fakeGroq(query: 'red panda habitat'),
      ),
    );

    await send(tester, QuickAction.gallery);

    expect(picker.sources, [ImagePickSource.gallery]);
    expect(queries, ['red panda habitat']);
    await tester.pumpAndSettle();
  });

  testWidgets('asks for a Groq key instead of opening the camera', (
    tester,
  ) async {
    final picker = FakeImagePicker(image: testPhoto);
    await pumpSearch(
      tester,
      imageSearch: fakeImageSearch(
        picker: picker,
        groq: fakeGroq(apiKey: null),
      ),
    );

    await send(tester, QuickAction.camera);

    expect(find.text(_en.photoSearchNeedsKeyOrServer), findsOneWidget);
    expect(picker.sources, isEmpty);
    expect(queries, isEmpty);
    await dismissSnackBars(tester);
  });

  testWidgets('does nothing when the user cancels the picker', (tester) async {
    final requests = <http.Request>[];
    await pumpSearch(
      tester,
      imageSearch: fakeImageSearch(
        picker: FakeImagePicker(),
        groq: fakeGroq(requests: requests),
      ),
    );

    await send(tester, QuickAction.gallery);

    expect(queries, isEmpty);
    expect(requests, isEmpty);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('says why the camera could not be opened', (tester) async {
    await pumpSearch(
      tester,
      imageSearch: fakeImageSearch(
        picker: FakeImagePicker(
          error: const ImagePickException('No camera for you.'),
        ),
      ),
    );

    await send(tester, QuickAction.camera);

    expect(find.text('No camera for you.'), findsOneWidget);
    expect(queries, isEmpty);
    await dismissSnackBars(tester);
  });

  testWidgets('says why Groq could not read the photo', (tester) async {
    await pumpSearch(
      tester,
      imageSearch: fakeImageSearch(groq: fakeGroq(status: 401)),
    );

    await send(tester, QuickAction.gallery);
    await tester.pumpAndSettle();

    expect(
      find.text('Groq rejected your API key. Check it in Settings.'),
      findsOneWidget,
    );
    expect(find.text(_en.photoSearchReading), findsNothing);
    expect(queries, isEmpty);
    await dismissSnackBars(tester);
  });

  testWidgets('falls back to a general message for unexpected errors', (
    tester,
  ) async {
    await pumpSearch(
      tester,
      imageSearch: fakeImageSearch(
        picker: FakeImagePicker(error: StateError('broken')),
      ),
    );

    await send(tester, QuickAction.gallery);

    expect(find.text(_en.photoSearchFailed), findsOneWidget);
    await dismissSnackBars(tester);
  });

  testWidgets('ignores a second photo search while one is running', (
    tester,
  ) async {
    final picker = FakeImagePicker(image: testPhoto);
    final groqAnswer = Completer<void>();
    await pumpSearch(
      tester,
      imageSearch: fakeImageSearch(
        picker: picker,
        groq: fakeGroq(hold: groqAnswer.future),
      ),
    );

    await send(tester, QuickAction.camera);
    await send(tester, QuickAction.gallery);
    groqAnswer.complete();
    await tester.pump();
    await tester.pump();

    expect(picker.sources, [ImagePickSource.camera]);
    expect(queries, ['Golden Gate Bridge history']);
    await tester.pumpAndSettle();
  });

  testWidgets('does nothing outside a QuickActionHost', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: QuickActionListener(
            onFocusSearch: focusNode.requestFocus,
            onStartVoice: () => voiceStarts.add('voice'),
            onQuery: queries.add,
            child: TextField(focusNode: focusNode),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(focusNode.hasFocus, isFalse);
  });

  group('in the app language', () {
    testWidgets('asks for a Groq key in Spanish', (tester) async {
      await pumpSearch(
        tester,
        locale: const Locale('es'),
        imageSearch: fakeImageSearch(
          picker: FakeImagePicker(image: testPhoto),
          groq: fakeGroq(apiKey: null),
        ),
      );

      await send(tester, QuickAction.camera);

      expect(
        find.text(
          'Para buscar con una foto, añade tu clave de API de Groq '
          'en Ajustes o elige para los resúmenes un servidor local con un '
          'modelo que entienda imágenes.',
        ),
        findsOneWidget,
      );
      await dismissSnackBars(tester);
    });

    testWidgets('says in French why Groq could not read the photo', (
      tester,
    ) async {
      await pumpSearch(
        tester,
        locale: const Locale('fr'),
        imageSearch: fakeImageSearch(groq: fakeGroq(status: 401)),
      );

      await send(tester, QuickAction.gallery);
      await tester.pumpAndSettle();

      expect(
        find.text(
          "Groq a refusé votre clé d'API. Vérifiez-la dans les paramètres.",
        ),
        findsOneWidget,
      );
      await dismissSnackBars(tester);
    });

    testWidgets('looks at the photo in Hindi', (tester) async {
      final groqAnswer = Completer<void>();
      await pumpSearch(
        tester,
        locale: const Locale('hi'),
        imageSearch: fakeImageSearch(
          picker: FakeImagePicker(image: testPhoto),
          groq: fakeGroq(hold: groqAnswer.future),
        ),
      );

      await send(tester, QuickAction.gallery);

      expect(find.text('आपकी फ़ोटो देखी जा रही है...'), findsOneWidget);
      groqAnswer.complete();
      await tester.pumpAndSettle();
      expect(queries, ['Golden Gate Bridge history']);
    });
  });
}
