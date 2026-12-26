import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_phone.dart';

final onlyIOS = TargetPlatformVariant.only(TargetPlatform.iOS);

Future<void> openPage(FakePhone phone, Widget page) async {
  final navigator = phone.tester.state<NavigatorState>(find.byType(Navigator));
  unawaited(navigator.push(MaterialPageRoute<void>(builder: (_) => page)));
  await phone.settle();
}

Future<void> swipeBack(FakePhone phone) async {
  await phone.tester.dragFrom(const Offset(5, 300), const Offset(300, 0));
  await phone.settle();
}
