import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:iconsax/iconsax.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'full_screen_image_bar.dart';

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
  static const double _closeDistance = 100;
  static const double _closeVelocity = 700;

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
          FullScreenImageBar(
            websiteName: widget.websiteName,
            favicon: widget.favicon,
          ),
        ],
      ),
    );
  }
}
