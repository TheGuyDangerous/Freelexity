import 'package:material_ui/material_ui.dart';

import 'web_picture_state.dart';

class WebPicture extends StatefulWidget {
  final String address;
  final Widget placeholder;
  final double? width;
  final double? height;
  final BoxFit fit;
  final EdgeInsets padding;

  const WebPicture({
    super.key,
    required this.address,
    required this.placeholder,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.padding = EdgeInsets.zero,
  });

  @override
  State<WebPicture> createState() => WebPictureState();
}
