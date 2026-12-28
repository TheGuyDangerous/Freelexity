import 'package:freelexity/widgets/common/glass/glass_button.dart';
import 'package:freelexity/widgets/common/glass/glass_segments.dart';
import 'package:freelexity/widgets/common/glass/glass_slider.dart';
import 'package:freelexity/widgets/common/glass/glass_style.dart';
import 'package:freelexity/widgets/common/glass/glass_switch.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

class PartsControls extends StatefulWidget {
  const PartsControls({super.key});

  @override
  State<PartsControls> createState() => _PartsControlsState();
}

class _PartsControlsState extends State<PartsControls> {
  bool _isOn = true;
  double _length = 3;
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    const nothing = SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          spacing: 16,
          children: [
            ListTile(
              title: const Text('Live answers'),
              trailing: GlassSwitch(
                value: _isOn,
                label: 'Live answers',
                onChanged: (value) => setState(() => _isOn = value),
                fallback: nothing,
              ),
            ),
            GlassSlider(
              value: _length,
              max: 5,
              divisions: 5,
              label: 'Length',
              onChanged: (value) => setState(() => _length = value),
              fallback: nothing,
            ),
            GlassSegments(
              titles: const ['History', 'Saved'],
              selected: _tab,
              onChanged: (index) => setState(() => _tab = index),
              fallback: nothing,
            ),
            GlassButton(
              text: 'Check key',
              icon: Iconsax.key,
              style: GlassStyle.prominent,
              onPressed: () {},
              fallback: nothing,
            ),
          ],
        ),
      ),
    );
  }
}
