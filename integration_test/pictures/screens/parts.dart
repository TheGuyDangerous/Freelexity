import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/common/glass/glass_menu_button.dart';
import 'package:freelexity/widgets/common/glass/glass_segments.dart';
import 'package:freelexity/widgets/common/glass/glass_slider.dart';
import 'package:freelexity/widgets/common/glass/glass_switch.dart';
import 'package:material_ui/material_ui.dart';

import '../stage.dart';
import 'parts_page.dart';

Future<void> showParts(Stage stage) async {
  await stage.open(const PartsPage());
  await stage.picture('parts');
  await stage.tester.drag(find.byType(ListView), const Offset(0, -130));
  await stage.rest();
  await stage.picture('parts_scrolled');
}

Future<void> showPartsMenu(Stage stage) async {
  await stage.open(const PartsPage());
  final button = find.byType(GlassMenuButton<int>).first;
  await stage.touch('tap', stage.tester.getCenter(button));
  await stage.rest();
  await stage.picture('parts_menu');
  await stage.touch('tap', const Offset(200, 700));
  await stage.rest();
}

Future<void> showTouchedParts(Stage stage) async {
  await stage.open(const PartsPage());
  final places = stage.tester;
  await stage.touch('tap', places.getCenter(find.byType(GlassSwitch)));
  final tabs = places.getRect(find.byType(GlassSegments));
  await stage.touch('tap', tabs.centerRight - const Offset(60, 0));
  final knob = places.getCenter(find.byType(GlassSlider));
  await stage.touch('drag', knob + const Offset(40, 0), [
    knob.dx - 100,
    knob.dy,
  ]);
  await stage.touch('drag', knob, [knob.dx, knob.dy - 60]);
  await stage.rest();
  await stage.picture('parts_touched');
}

Future<void> showCoveredParts(Stage stage) async {
  await stage.open(const PartsPage());
  final page = stage.navigator.context;
  showDialog<void>(
    context: page,
    builder: (_) => const AlertDialog(title: Text('A dialog above the glass')),
  ).ignore();
  await stage.rest();
  await stage.picture('parts_dialog');
  stage.navigator.pop();
  await stage.rest();
  showModalBottomSheet<void>(
    context: page,
    isScrollControlled: true,
    builder: (_) => const FractionallySizedBox(
      heightFactor: 0.7,
      child: Center(child: Text('A sheet above the glass')),
    ),
  ).ignore();
  await stage.rest();
  await stage.picture('parts_sheet');
}
