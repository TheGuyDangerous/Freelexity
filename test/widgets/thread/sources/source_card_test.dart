import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax/iconsax.dart';

import '../../../helpers/thread/sources_page.dart';

void main() {
  testWidgets('a video shows its picture with a play mark', (tester) async {
    await tester.pumpWidget(
      sources([
        {
          'title': 'How bees make honey',
          'url': 'https://www.google.com/goto?url=1',
          'site': 'YouTube',
          'picture': 'https://img.example/bees.jpg',
          'isVideo': true,
        },
        {'title': 'Honey', 'url': 'https://example.com/honey'},
      ]),
    );
    await tester.tap(find.text('Sources'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Iconsax.play5), findsOneWidget);
    expect(networkImageUrls(tester), contains('https://img.example/bees.jpg'));
  });
}
