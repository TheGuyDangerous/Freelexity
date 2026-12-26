import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../l10n/l10n.dart';
import '../../../theme/theme_provider.dart';
import 'accent_color_choice.dart';

class AccentColorDialog extends StatelessWidget {
  static const List<Color> colors = [
    Colors.blue,
    Colors.red,
    Colors.green,
    Colors.purple,
    Colors.orange,
    Colors.teal,
    Colors.pink,
    Colors.indigo,
    Colors.cyan,
    Colors.amber,
    Colors.lime,
    Colors.brown,
    Colors.grey,
    Colors.blueGrey,
    Colors.deepOrange,
    Colors.deepPurple,
    Colors.indigo,
    Colors.pink,
  ];

  const AccentColorDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return AlertDialog(
      title: Text(context.l10n.settingsAccentColorDialogTitle),
      content: SizedBox(
        width: 300,
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final color in colors)
              AccentColorChoice(
                color: color,
                isSelected: themeProvider.seedColor == color,
                onTap: () {
                  themeProvider.updateSeedColor(color);
                  Navigator.of(context).pop();
                },
              ),
          ],
        ),
      ),
    );
  }
}
