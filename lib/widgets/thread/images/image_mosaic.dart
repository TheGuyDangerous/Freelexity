import 'package:material_ui/material_ui.dart';

class ImageMosaic extends StatelessWidget {
  final List<Widget> tiles;

  const ImageMosaic({super.key, required this.tiles});

  @override
  Widget build(BuildContext context) {
    final rest = tiles.skip(1).take(4).toList();
    final columns = rest.length == 4 ? 2 : 1;
    final rows = rest.length == 1 ? 1 : 2;

    return Container(
      height: 200,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Expanded(child: tiles.first),
          if (rest.isNotEmpty)
            Expanded(
              child: Column(
                spacing: 8,
                children: [
                  for (var row = 0; row < rows; row++)
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 8,
                        children: [
                          for (var i = 0; i < columns; i++)
                            Expanded(child: rest[row * columns + i]),
                        ],
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
