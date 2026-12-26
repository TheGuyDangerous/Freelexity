import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/thread/image_section_page.dart';

List<String> imageUrls(WidgetTester tester) {
  return tester
      .widgetList<Image>(find.byType(Image))
      .map((image) => (image.image as NetworkImage).url)
      .toList();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('renders nothing without images', (tester) async {
    await pumpImages(tester, []);

    expect(find.byType(Image), findsNothing);
    expect(find.byType(GridView), findsNothing);
  });

  testWidgets('shows one image large and fills the grid with placeholders', (
    tester,
  ) async {
    await pumpImages(tester, [image('a')]);

    expect(imageUrls(tester), ['https://img.example/a.jpg']);
    expect(
      find.descendant(
        of: find.byType(GridView),
        matching: find.byIcon(Iconsax.image),
      ),
      findsNWidgets(4),
    );
  });

  testWidgets('puts the first image large and the rest in the grid', (
    tester,
  ) async {
    await pumpImages(tester, [image('a'), image('b'), image('c')]);

    expect(imageUrls(tester), [
      'https://img.example/a.jpg',
      'https://img.example/b.jpg',
      'https://img.example/c.jpg',
    ]);
    final grid = tester.widget<GridView>(find.byType(GridView));
    expect(
      (grid.childrenDelegate as SliverChildListDelegate).children,
      hasLength(2),
    );
    final gridImages = find.descendant(
      of: find.byType(GridView),
      matching: find.byType(Image),
    );
    expect(gridImages, findsNWidgets(2));
  });
}
