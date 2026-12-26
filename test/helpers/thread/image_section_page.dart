import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/widgets/thread/images/image_section.dart';
import 'package:material_ui/material_ui.dart';

import '../app/themed_app.dart';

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
  List<Map<String, String?>> images, {
  Locale locale = L10n.fallbackLocale,
}) async {
  await tester.pumpWidget(
    themedApp(
      locale: locale,
      Scaffold(body: ImageSection(images: images)),
    ),
  );
  await tester.pump();
}

Future<void> openImage(WidgetTester tester, {int index = 0}) async {
  await tester.tap(find.byType(Image).at(index));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}
