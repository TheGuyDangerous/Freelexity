import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import 'clipboard_helper.dart';

Future<void> shareText(
  String text, {
  required Rect origin,
  required String copiedMessage,
}) async {
  try {
    await SharePlus.instance.share(
      ShareParams(text: text, sharePositionOrigin: origin),
    );
  } catch (error) {
    debugPrint('Could not open the share sheet: $error');
    await copyToClipboard(text, message: copiedMessage);
  }
}
