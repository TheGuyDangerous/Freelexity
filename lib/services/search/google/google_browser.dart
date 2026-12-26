import 'package:flutter/widgets.dart';

abstract interface class GoogleBrowser {
  Widget get view;

  bool get hasFailed;

  Future<void> open(Uri address);

  Future<String?> run(String scriptName);

  Future<void> goBack();

  Future<void> leave();

  Future<void> reset();
}
