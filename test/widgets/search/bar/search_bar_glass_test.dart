import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/photo/picked_image.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/glass/fake_glass.dart';
import '../../../helpers/search/search_bar_page.dart';

void main() {
  late FakeGlass glass;
  setUp(() => glass = FakeGlass());

  testWidgets('the camera opens the menu of iOS', (tester) async {
    final picked = <ImagePickSource>[];
    await SearchBarPage(tester).show(onPhotoSearch: picked.add);

    final menu = glass.look('button')['menu']! as List<Object?>;
    expect(
      [for (final item in menu) (item! as Map<Object?, Object?>)['title']],
      ['Search with the camera', 'Search with a photo'],
    );
    await glass.change('button', 0);
    await glass.change('button', 1);
    expect(picked, [ImagePickSource.camera, ImagePickSource.gallery]);
  });

  testWidgets('the microphone becomes the send button', (tester) async {
    final bar = SearchBarPage(tester);
    await bar.show();
    await tester.pump();
    expect(glass.look('button')['icon'], Iconsax.microphone.codePoint);
    await glass.change('button', null);
    expect(bar.micPresses, 1);

    final sent = glass.listen('button');
    await tester.enterText(find.byType(TextField), 'jaguar');
    await tester.pump();
    final look = sent.last.arguments as Map<Object?, Object?>;
    expect(look['icon'], Iconsax.send_1.codePoint);
    expect(look['style'], 'filled');
    await glass.change('button', null);
    expect(bar.submitted, ['jaguar']);
  });

  testWidgets('stop and send are both there while listening', (tester) async {
    final bar = SearchBarPage(tester);
    bar.controller.text = 'jag';
    await bar.show(isListening: true);

    expect(glass.look('button')['icon'], Iconsax.stop_circle.codePoint);
    expect(glass.look('button', 1)['icon'], Iconsax.send_1.codePoint);
  });
}
