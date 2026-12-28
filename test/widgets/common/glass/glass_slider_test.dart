import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/common/glass/glass_slider.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/glass/fake_glass.dart';

void main() {
  testWidgets('gives the exact value of a step', (tester) async {
    final glass = FakeGlass();
    final changes = <double>[];
    final ends = <double>[];
    await tester.pumpWidget(
      MaterialApp(
        home: GlassSlider(
          value: 1,
          min: 0.5,
          max: 2,
          divisions: 15,
          label: 'Speed',
          onChanged: changes.add,
          onChangeEnd: ends.add,
          fallback: const Placeholder(),
        ),
      ),
    );
    await tester.pump();

    await glass.change('slider', 1.100000023841858);
    await glass.change('slider', 2.0);
    await glass.change('slider', {'end': 1.899999976158142});

    expect(changes, [1.1, 2]);
    expect(ends, [1.9]);
  });
}
