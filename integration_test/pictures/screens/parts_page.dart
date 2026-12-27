import 'package:freelexity/widgets/common/glass/glass_surface.dart';
import 'package:material_ui/material_ui.dart';

import 'parts_bar.dart';
import 'parts_controls.dart';

class PartsPage extends StatelessWidget {
  const PartsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(16, 130, 16, 130),
            children: [
              const PartsControls(),
              for (var i = 0; i < 20; i++)
                Container(
                  height: 90,
                  margin: const EdgeInsets.only(top: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.primaries[i % 18].shade300,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('Row $i', style: theme.textTheme.titleLarge),
                ),
            ],
          ),
          const PositionedDirectional(
            top: 64,
            start: 16,
            end: 16,
            child: PartsBar(),
          ),
          const Positioned(
            left: 16,
            right: 16,
            bottom: 40,
            child: GlassSurface(
              fallback: SizedBox.shrink(),
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('A glass surface over the rows'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
