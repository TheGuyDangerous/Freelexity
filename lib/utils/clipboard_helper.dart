import 'dart:async';

import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';

Future<void> copyToClipboard(String text, {String? message}) async {
  await Clipboard.setData(ClipboardData(text: text));
  unawaited(
    Fluttertoast.showToast(
      msg: message ?? L10n.current.copiedToClipboard,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 1,
      backgroundColor: Colors.grey[800],
      textColor: Colors.white,
      fontSize: 16.0,
    ),
  );
}
