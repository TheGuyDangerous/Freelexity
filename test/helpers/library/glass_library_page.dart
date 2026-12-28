import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/utils/liquid_glass.dart';

import '../app/plugin_mocks.dart';
import '../glass/fake_glass.dart';
import 'library_page.dart';

class GlassLibraryPage {
  final FakeGlass glass = FakeGlass();
  final List<MethodCall> shown = [];

  GlassLibraryPage({int? alert, int? menu}) {
    mockChannel(LiquidGlass.channel.name, (call) {
      shown.add(call);
      return call.method == 'alert' ? alert : menu;
    });
  }

  Future<void> open(WidgetTester tester) async {
    fillLibrary();
    await pumpLibrary(tester);
    await tester.pumpAndSettle();
  }

  Future<void> press(WidgetTester tester, List<Object?> button) async {
    await glass.change('buttonBar', button);
    await tester.pumpAndSettle();
  }

  Object? textOf(String name, [int call = 0]) =>
      (shown[call].arguments as Map<Object?, Object?>)[name];
}
