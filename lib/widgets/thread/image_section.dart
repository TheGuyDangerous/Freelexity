import 'package:material_ui/material_ui.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../theme/theme_provider.dart';
import 'full_screen_image.dart';

class ImageSection extends StatelessWidget {
  final List<Map<String, String?>> images;

  const ImageSection({super.key, required this.images});

  static const double _height = 200;
  static const double _gap = 8;

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) {
      return const SizedBox.shrink();
    }

    final themeProvider = Provider.of<ThemeProvider>(context);

    return SizedBox(
      height: _height,
      child: Row(
        children: [
          Expanded(
            flex: 1,
            child: Container(
              margin: const EdgeInsetsDirectional.only(start: 16, end: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: images.isNotEmpty
                    ? _buildTappableImage(context, images[0], themeProvider)
                    : _buildPlaceholder(themeProvider),
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 8, end: 16),
              child: LayoutBuilder(
                builder: (context, constraints) =>
                    _buildGrid(context, constraints.maxWidth, themeProvider),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Two rows of two that fill the height at any width. It must not scroll:
  /// it would take the drags that are meant for the page.
  Widget _buildGrid(
    BuildContext context,
    double width,
    ThemeProvider themeProvider,
  ) {
    return GridView.count(
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: (width - _gap) / (_height - _gap),
      mainAxisSpacing: _gap,
      crossAxisSpacing: _gap,
      padding: EdgeInsets.zero,
      children: images.length > 1
          ? images.skip(1).take(4).map((imageData) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _buildTappableImage(context, imageData, themeProvider),
              );
            }).toList()
          : List.generate(4, (index) => _buildPlaceholder(themeProvider)),
    );
  }

  Widget _buildTappableImage(
    BuildContext context,
    Map<String, String?> imageData,
    ThemeProvider themeProvider,
  ) {
    return GestureDetector(
      onTap: () => _openFullScreenImage(context, imageData),
      child: Hero(
        tag: imageData['url'] ?? '',
        child: Image.network(
          imageData['url'] ?? '',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            debugPrint('Error loading image: $error');
            return _buildPlaceholder(themeProvider);
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              color: themeProvider.isDarkMode
                  ? Colors.grey[800]
                  : Colors.grey[200],
              child: Center(
                child: CircularProgressIndicator(
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                      : null,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPlaceholder(ThemeProvider themeProvider) {
    return Container(
      color: themeProvider.isDarkMode ? Colors.grey[800] : Colors.grey[200],
      child: Center(
        child: Icon(
          Iconsax.image,
          color: themeProvider.isDarkMode ? Colors.white70 : Colors.black54,
          size: 40,
        ),
      ),
    );
  }

  void _openFullScreenImage(
    BuildContext context,
    Map<String, String?> imageData,
  ) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        opaque: false,
        pageBuilder: (BuildContext context, _, _) {
          return FullScreenImage(
            imageUrl: imageData['url'] ?? '',
            websiteName:
                imageData['websiteName'] ?? context.l10n.imageSourceUnknown,
            favicon: imageData['favicon'],
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }
}
