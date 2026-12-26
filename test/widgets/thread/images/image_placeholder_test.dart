import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/thread/image_section_page.dart';

Color? placeholderColor(WidgetTester tester) {
  final placeholder = find.ancestor(
    of: find.byIcon(Iconsax.image).first,
    matching: find.byType(Container),
  );
  return tester.widget<Container>(placeholder.first).color;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('swaps an image that fails to load for a placeholder', (
    tester,
  ) async {
    await pumpImages(tester, [image('a'), image('b')]);
    await tester.pump();

    final largeSlot = find.byType(ClipRRect).first;
    expect(
      find.descendant(of: largeSlot, matching: find.byIcon(Iconsax.image)),
      findsOneWidget,
    );
    expect(find.byIcon(Iconsax.image), findsNWidgets(2));
  });

  testWidgets('placeholders follow the dark theme', (tester) async {
    await pumpImages(tester, [image('a')]);

    expect(placeholderColor(tester), Colors.grey[800]);
  });

  testWidgets('placeholders follow the light theme', (tester) async {
    SharedPreferences.setMockInitialValues({'isDarkMode': false});
    await pumpImages(tester, [image('a')]);

    expect(placeholderColor(tester), Colors.grey[200]);
  });
}
