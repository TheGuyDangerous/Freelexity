import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/widgets/thread/sources/sources_section.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';

final results = <Map<String, dynamic>>[
  {
    'title': '  Jaguar \n\n facts\t',
    'url': 'https://en.wikipedia.org/wiki/Jaguar',
    'scrapedContent': 'The jaguar is\n\na large cat.',
  },
  {'title': 'Jaguar Cars', 'url': 'https://www.jaguar.com/models'},
  {'title': 'Jacksonville Jaguars', 'url': 'https://www.jaguars.com'},
];

Widget sources(
  List<Map<String, dynamic>> searchResults, {
  Locale locale = L10n.fallbackLocale,
}) {
  return localizedApp(
    locale: locale,
    home: Scaffold(
      body: SingleChildScrollView(
        child: SourcesSection(searchResults: searchResults),
      ),
    ),
  );
}

Future<void> openSource(
  WidgetTester tester,
  String host, {
  String title = 'Sources',
}) async {
  await tester.tap(find.text(title));
  await tester.pumpAndSettle();
  await tester.tap(find.text(host));
  await tester.pumpAndSettle();
}

Finder inSheet(String text) =>
    find.descendant(of: find.byType(BottomSheet), matching: find.text(text));

List<String> networkImageUrls(WidgetTester tester) {
  return tester
      .widgetList<Image>(find.byType(Image))
      .map((image) => (image.image as NetworkImage).url)
      .toList();
}
