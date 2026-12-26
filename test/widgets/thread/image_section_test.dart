import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:freelexity/widgets/thread/full_screen_image.dart';
import 'package:freelexity/widgets/thread/image_section.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n.dart';

Map<String, String?> image(
  String name, {
  String? websiteName,
  String? favicon,
}) {
  return {
    'url': 'https://img.example/$name.jpg',
    'websiteName': websiteName,
    'favicon': favicon,
  };
}

Future<void> pumpImages(
  WidgetTester tester,
  List<Map<String, String?>> images,
) async {
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: MaterialApp(
        home: Scaffold(body: ImageSection(images: images)),
      ),
    ),
  );
  // Let ThemeProvider finish reading its saved settings.
  await tester.pump();
}

List<String> imageUrls(WidgetTester tester) {
  return tester
      .widgetList<Image>(find.byType(Image))
      .map((image) => (image.image as NetworkImage).url)
      .toList();
}

Color? placeholderColor(WidgetTester tester) {
  final placeholder = find.ancestor(
    of: find.byIcon(Iconsax.image).first,
    matching: find.byType(Container),
  );
  return tester.widget<Container>(placeholder.first).color;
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

  testWidgets('swaps an image that fails to load for a placeholder', (
    tester,
  ) async {
    // Network requests in widget tests answer 400, so the image cannot load.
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

  testWidgets('opens a tapped image full screen with its source', (
    tester,
  ) async {
    await pumpImages(tester, [
      image('a'),
      image(
        'b',
        websiteName: 'Wildlife Weekly',
        favicon: 'https://img.example/icon.png',
      ),
    ]);

    await tester.tap(find.byType(Image).at(1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final fullScreen = tester.widget<FullScreenImage>(
      find.byType(FullScreenImage),
    );
    expect(fullScreen.imageUrl, 'https://img.example/b.jpg');
    expect(fullScreen.websiteName, 'Wildlife Weekly');
    expect(fullScreen.favicon, 'https://img.example/icon.png');
  });

  testWidgets('calls an image\'s source "Unknown" when it has no name', (
    tester,
  ) async {
    await pumpImages(tester, [image('a')]);

    await tester.tap(find.byType(Image));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final fullScreen = tester.widget<FullScreenImage>(
      find.byType(FullScreenImage),
    );
    expect(fullScreen.websiteName, 'Unknown');
    expect(fullScreen.favicon, isNull);
  });

  testWidgets('names an image of an unknown site in the app language', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: localizedApp(
          locale: const Locale('es'),
          home: Scaffold(body: ImageSection(images: [image('a')])),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byType(Image));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final viewer = tester.widget<FullScreenImage>(find.byType(FullScreenImage));
    expect(viewer.websiteName, 'Desconocido');
  });

  testWidgets('a swipe down closes a full screen image, a small one does not', (
    tester,
  ) async {
    await pumpImages(tester, [image('a')]);
    await tester.tap(find.byType(Image));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final fullScreen = find.byType(FullScreenImage);

    final finger = await tester.startGesture(tester.getCenter(fullScreen));
    await finger.moveBy(const Offset(0, 60));
    await tester.pump(const Duration(seconds: 1));
    await finger.up();
    await tester.pump(const Duration(milliseconds: 400));
    expect(fullScreen, findsOneWidget);

    await tester.drag(fullScreen, const Offset(0, 250));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(fullScreen, findsNothing);
    expect(find.byType(ImageSection), findsOneWidget);
  });
}
