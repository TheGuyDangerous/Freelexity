import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:iconsax/iconsax.dart';
import 'package:cached_network_image/cached_network_image.dart';

/// Shows one image on black. The close button or a swipe down closes it.
class FullScreenImage extends StatefulWidget {
  final String imageUrl;
  final String websiteName;
  final String? favicon;

  const FullScreenImage({
    super.key,
    required this.imageUrl,
    required this.websiteName,
    this.favicon,
  });

  @override
  State<FullScreenImage> createState() => _FullScreenImageState();
}

class _FullScreenImageState extends State<FullScreenImage> {
  /// A drag this far down, or a flick this fast, closes the image.
  static const double _closeDistance = 100;
  static const double _closeVelocity = 700;

  /// How far the finger has pulled the image down.
  double _drag = 0;
  bool _dragging = false;

  void _onDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragging = true;
      _drag = max(0, _drag + details.delta.dy);
    });
  }

  void _onDragEnd(DragEndDetails details) {
    if (_drag > _closeDistance ||
        (_drag > 0 && details.velocity.pixelsPerSecond.dy > _closeVelocity)) {
      Navigator.of(context).pop();
    } else {
      _onDragCancel();
    }
  }

  void _onDragCancel() {
    setState(() {
      _dragging = false;
      _drag = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // The page below shows through while the image is pulled away.
      backgroundColor: Colors.black.withValues(
        alpha: max(0.4, 1 - _drag / 400),
      ),
      body: Stack(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onVerticalDragUpdate: _onDragUpdate,
            onVerticalDragEnd: _onDragEnd,
            onVerticalDragCancel: _onDragCancel,
            child: AnimatedContainer(
              duration: _dragging
                  ? Duration.zero
                  : const Duration(milliseconds: 200),
              transform: Matrix4.translationValues(0, _drag, 0),
              child: Hero(
                tag: widget.imageUrl,
                child: Center(
                  child: CachedNetworkImage(
                    imageUrl: widget.imageUrl,
                    fit: BoxFit.contain,
                    placeholder: (context, url) =>
                        const CircularProgressIndicator(),
                    errorWidget: (context, url, error) =>
                        const Icon(Iconsax.image),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Iconsax.close_square, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Row(
                    children: [
                      if (widget.favicon != null)
                        Image.network(
                          widget.favicon!,
                          width: 16,
                          height: 16,
                          errorBuilder: (context, error, stackTrace) =>
                              const SizedBox(width: 16),
                        ),
                      const SizedBox(width: 8),
                      Text(
                        widget.websiteName,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
