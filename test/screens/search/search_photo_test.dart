import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/screens/search/search_screen.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:freelexity/widgets/quick_actions/quick_action_host.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n/l10n.dart';
import '../../helpers/app/plugin_mocks.dart';
import '../../helpers/app/route_recorder.dart';
import '../../helpers/photo/fake_image_search.dart';
import '../../helpers/photo/fake_photo_picker.dart';
import '../../helpers/home_widget/fake_quick_action_source.dart';

import 'package:freelexity/services/photo/picked_image.dart';

void main() {
  late FakePhotoPicker picker;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    mockTtsChannel();
    mockToastChannel();
    picker = FakePhotoPicker(image: testPhoto);
  });

  late RouteRecorder routes;

  Future<void> pumpSearch(WidgetTester tester) async {
    usePhoneSize(tester);
    routes = RouteRecorder();
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: MaterialApp(
          navigatorObservers: [routes],
          localizationsDelegates: L10n.delegates,
          supportedLocales: L10n.supportedLocales,
          home: QuickActionHost(
            source: FakeQuickActionSource(),
            imageSearch: fakeImageSearch(
              picker: picker,
              describer: fakeDescriber(query: 'Eiffel Tower history'),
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

      await tester.tap(find.byKey(const Key('photo-search')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byKey(Key(option)));
      await tester.pump();
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(picker.sources, [source]);
      final searches = routes.pages.whereType<ThreadLoadingScreen>();
      expect(searches.map((page) => page.query), ['Eiffel Tower history']);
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
