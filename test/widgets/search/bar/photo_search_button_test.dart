import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/search/search_bar_page.dart';

import 'package:freelexity/services/photo/picked_image.dart';

void main() {
  final photo = find.byKey(const Key('photo-search'));

  testWidgets('offers the camera and the gallery', (tester) async {
    final bar = SearchBarPage(tester);
    final picked = <ImagePickSource>[];
    await bar.show(onPhotoSearch: picked.add);

    await tester.tap(photo);
    await tester.pumpAndSettle();
    expect(find.text('Search with the camera'), findsOneWidget);
    expect(find.text('Search with a photo'), findsWidgets);
    await tester.tap(find.byKey(const Key('photo-search-camera')));
    await tester.pumpAndSettle();

    await tester.tap(photo);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('photo-search-gallery')));
    await tester.pumpAndSettle();

    expect(picked, [ImagePickSource.camera, ImagePickSource.gallery]);
  });

  testWidgets('is there only for an empty, quiet search bar', (tester) async {
    final bar = SearchBarPage(tester);
    await bar.show();
    expect(photo, findsNothing, reason: 'nobody turns photos into queries');

    await bar.show(onPhotoSearch: (_) {});
    expect(photo, findsOneWidget);

    await bar.show(onPhotoSearch: (_) {}, isListening: true);
    expect(photo, findsNothing);

    bar.controller.text = 'typed question';
    await bar.show(onPhotoSearch: (_) {});
    expect(photo, findsNothing);
  });

  testWidgets('fits the narrowest phone next to the microphone', (
    tester,
  ) async {
    final bar = SearchBarPage(tester);
    await bar.show(onPhotoSearch: (_) {}, width: 320);

    expect(tester.takeException(), isNull);
    expect(SearchBarPage.microphone, findsOneWidget);
  });
}
