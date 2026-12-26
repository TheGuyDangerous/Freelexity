import 'package:fluttertoast/fluttertoast.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../llm/summarization_provider.dart';
import 'search_exceptions.dart';

String searchErrorMessage(Object error) {
  if (error is SearchException) return error.userMessage;
  if (error is SummarizationException) return error.message;
  return L10n.current.searchConnectionError;
}

void showSearchErrorToast(String message) {
  Fluttertoast.showToast(
    msg: message,
    toastLength: Toast.LENGTH_LONG,
    gravity: ToastGravity.BOTTOM,
    timeInSecForIosWeb: 4,
    backgroundColor: Colors.red,
    textColor: Colors.white,
    fontSize: 16.0,
  );
}
