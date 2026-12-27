import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/thread/images/thread_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/thread/image_section_page.dart';
import '../../../helpers/thread/sources_page.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('renders nothing without images', (tester) async {
    await pumpImages(tester, []);

    expect(find.byType(Image), findsNothing);
  });

  for (var count = 1; count <= 5; count++) {
    testWidgets('fills the whole row with $count images', (tester) async {
      await pumpImages(tester, [for (var i = 0; i < count; i++) image('$i')]);

      final tiles = find.byType(ThreadImage);
      expect(tiles, findsNWidgets(count == 4 ? 3 : count));
      expect(tester.getSize(tiles.first).height, 200);
      expect(
        tester.getRect(tiles.last).bottomRight,
        const Offset(784, 200),
        reason: 'no hole at the end of the row',
      );
    });
  }

  testWidgets('shows the small picture of Google, which always loads', (
    tester,
  ) async {
    await pumpImages(tester, [
      {...image('a'), 'thumbnail': 'https://img.example/small.jpg'},
    ]);

    expect(networkImageUrls(tester), ['https://img.example/small.jpg']);
  });
}
