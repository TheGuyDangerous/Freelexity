import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/common/glass/glass_button.dart';
import 'package:freelexity/widgets/common/glass/glass_menu_button.dart';
import 'package:freelexity/widgets/common/glass/glass_menu_item.dart';
import 'package:freelexity/widgets/common/glass/glass_segments.dart';
import 'package:freelexity/widgets/common/glass/glass_slider.dart';
import 'package:freelexity/widgets/common/glass/glass_surface.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/glass/fake_glass.dart';

void main() {
  final changes = <Object>[];
  const old = Text('old');
  final menu = GlassMenuButton<String>(
    symbol: 'camera',
    label: 'Photo',
    items: const [
      GlassMenuItem(value: 'a', title: 'Camera'),
      GlassMenuItem(value: 'b', title: 'Gallery'),
    ],
    onSelected: changes.add,
    fallback: old,
  );
  final parts = <(String, Widget, Object?, Object?)>[
    (
      'button',
      GlassButton(text: 'Skip', onPressed: () => changes.add(1), fallback: old),
      null,
      1,
    ),
    (
      'segments',
      GlassSegments(
        titles: const ['One', 'Two'],
        selected: 0,
        onChanged: changes.add,
        fallback: old,
      ),
      1,
      1,
    ),
    (
      'slider',
      GlassSlider(
        value: 0,
        label: 'Length',
        onChanged: changes.add,
        fallback: old,
      ),
      0.5,
      0.5,
    ),
    ('surface', const GlassSurface(fallback: old, child: Text('new')), 0, null),
    ('button', menu, 1, 'b'),
  ];
  Future<void> show(WidgetTester tester, Widget part) async {
    changes.clear();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: part)));
    await tester.pump();
  }

  for (final (type, part, sent, change) in parts) {
    testWidgets('${part.runtimeType} is drawn by iOS', (tester) async {
      final glass = FakeGlass();
      await show(tester, part);
      expect(find.text('old'), findsNothing);
      await glass.change(type, sent);
      expect(changes, change == null ? isEmpty : [change]);
    });

    testWidgets('${part.runtimeType} without glass', (tester) async {
      await show(tester, part);
      expect(find.text('old'), findsOneWidget);
    });
  }
}
