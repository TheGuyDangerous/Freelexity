import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/thread/images/full_screen_image.dart';
import 'package:freelexity/widgets/thread/images/image_section.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/thread/image_section_page.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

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

    await openImage(tester, index: 1);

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

    await openImage(tester);

    final fullScreen = tester.widget<FullScreenImage>(
      find.byType(FullScreenImage),
    );
    expect(fullScreen.websiteName, 'Unknown');
    expect(fullScreen.favicon, isNull);
  });

  testWidgets('names an image of an unknown site in the app language', (
    tester,
  ) async {
    await pumpImages(tester, [image('a')], locale: const Locale('es'));

    await openImage(tester);

    final viewer = tester.widget<FullScreenImage>(find.byType(FullScreenImage));
    expect(viewer.websiteName, 'Desconocido');
  });

  testWidgets('a swipe down closes a full screen image, a small one does not', (
    tester,
  ) async {
    await pumpImages(tester, [image('a')]);
    await openImage(tester);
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
