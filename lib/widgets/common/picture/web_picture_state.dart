import 'package:material_ui/material_ui.dart';

import 'web_picture.dart';

class WebPictureState extends State<WebPicture> {
  late ImageProvider _image = _imageFrom(widget.address);

  @override
  void didUpdateWidget(WebPicture oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.address != oldWidget.address) {
      _image = _imageFrom(widget.address);
    }
  }

  ImageProvider _imageFrom(String address) {
    if (!address.startsWith('data:')) return NetworkImage(address);
    try {
      return MemoryImage(UriData.parse(address).contentAsBytes());
    } on FormatException {
      return NetworkImage(address);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: Image(
        image: _image,
        fit: widget.fit,
        gaplessPlayback: true,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
        frameBuilder: (context, picture, frame, isReady) => AnimatedSwitcher(
          duration: Duration(milliseconds: isReady ? 0 : 200),
          layoutBuilder: (child, leaving) =>
              Stack(fit: StackFit.passthrough, children: [...leaving, ?child]),
          child: frame == null
              ? widget.placeholder
              : Padding(padding: widget.padding, child: picture),
        ),
        errorBuilder: (context, error, stackTrace) => widget.placeholder,
      ),
    );
  }
}
