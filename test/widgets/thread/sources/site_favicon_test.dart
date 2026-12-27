import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/thread/sources/site_favicon.dart';
import 'package:material_ui/material_ui.dart';

const _icon =
    'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAA'
    'DUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

void main() {
  Future<List<ImageProvider>> pumpFavicon(
    WidgetTester tester,
    String site, {
    String? icon,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SiteFavicon(site: site, icon: icon),
        ),
      ),
    );
    await tester.pump();
    return [
      for (final image in tester.widgetList<Image>(find.byType(Image)))
        image.image,
    ];
  }

  for (final (site, domain) in [
    ('YouTube', 'youtube.com'),
    ('Facebook', 'facebook.com'),
    ('en.wikipedia.org', 'en.wikipedia.org'),
  ]) {
    testWidgets('finds the icon of $site', (tester) async {
      final images = await pumpFavicon(tester, site);

      expect(
        (images.first as NetworkImage).url,
        'https://www.google.com/s2/favicons?domain=$domain&sz=64',
      );
    });
  }

  testWidgets('an unknown name keeps the icon of the result page', (
    tester,
  ) async {
    final images = await pumpFavicon(tester, 'Blossom Farm', icon: _icon);

    expect(images.single, isA<MemoryImage>());
  });

  testWidgets('a site without an icon gets its first letter', (tester) async {
    await pumpFavicon(tester, 'blossom Farm');

    expect(find.text('B'), findsOneWidget);
    expect(find.byIcon(Icons.public), findsNothing);
  });
}
