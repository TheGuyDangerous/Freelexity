// The photo button of the search bar: the in-app way to the photo search
// that the home screen widget's camera and gallery buttons start, and the
// only one on iOS.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/custom_page_route.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/screens/search/search_screen.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:freelexity/services/image_picker_service.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:freelexity/widgets/quick_actions/quick_action_host.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n.dart';
import '../../helpers/plugin_mocks.dart';
import '../../widgets/quick_actions/fakes.dart';

void main() {
  late FakeImagePicker picker;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    mockTtsChannel();
    mockToastChannel();
    picker = FakeImagePicker(image: testPhoto);
  });

  late _Pushes pushes;

  Future<void> pumpSearch(WidgetTester tester) async {
    usePhoneSize(tester);
    pushes = _Pushes();
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: MaterialApp(
          navigatorObservers: [pushes],
          localizationsDelegates: L10n.delegates,
          supportedLocales: L10n.supportedLocales,
          home: QuickActionHost(
            source: FakeQuickActionSource(),
            imageSearch: fakeImageSearch(
              picker: picker,
              groq: fakeGroq(query: 'Eiffel Tower history'),
            ),
            child: const SearchScreen(),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  for (final (option, source) in [
    ('photo-search-camera', ImagePickSource.camera),
    ('photo-search-gallery', ImagePickSource.gallery),
  ]) {
    testWidgets('searches for what a ${source.name} photo shows', (
      tester,
    ) async {
      await pumpSearch(tester);

      // The suggestions keep scrolling, so the screen never settles.
      await tester.tap(find.byKey(const Key('photo-search')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byKey(Key(option)));
      await tester.pump();
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(picker.sources, [source]);
      expect(pushes.loadingQueries, ['Eiffel Tower history']);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  }

  testWidgets('is not offered without a host to read the photo', (
    tester,
  ) async {
    usePhoneSize(tester);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: localizedApp(home: const SearchScreen()),
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('photo-search')), findsNothing);
  });
}

/// The questions the search screen opened a loading screen for.
class _Pushes extends NavigatorObserver {
  final List<String> loadingQueries = [];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    final page = route is CustomPageRoute ? route.child : null;
    if (page is ThreadLoadingScreen) loadingQueries.add(page.query);
  }
}
