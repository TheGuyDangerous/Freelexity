import 'package:material_ui/material_ui.dart';

class GlassButtonSpace extends StatelessWidget {
  static const double fontSize = 17;

  final String text;
  final bool hasSymbol;

  const GlassButtonSpace({
    super.key,
    required this.text,
    required this.hasSymbol,
  });

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: EdgeInsets.symmetric(
          horizontal: hasSymbol ? 34 : 20,
          vertical: 10,
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Opacity(
            opacity: 0,
            child: Text(
              text,
              maxLines: 1,
              style: const TextStyle(
                fontFamily: 'CupertinoSystemText',
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
