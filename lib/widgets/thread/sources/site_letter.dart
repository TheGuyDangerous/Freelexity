import 'package:material_ui/material_ui.dart';

class SiteLetter extends StatelessWidget {
  final String site;

  const SiteLetter({super.key, required this.site});

  @override
  Widget build(BuildContext context) {
    final name = site.trim();
    final hue = name.codeUnits.fold(0, (sum, unit) => sum * 31 + unit) % 360;

    return ExcludeSemantics(
      child: Container(
        alignment: Alignment.center,
        color: HSLColor.fromAHSL(1, hue.toDouble(), 0.5, 0.34).toColor(),
        child: Text(
          name.isEmpty ? '?' : name.characters.first.toUpperCase(),
          textScaler: TextScaler.noScaling,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            height: 1,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
