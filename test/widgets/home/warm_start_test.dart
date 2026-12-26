import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/on_device_model_host.dart';
import 'package:freelexity/services/search/google/google_links.dart';
import 'package:freelexity/services/search/shared_search_state.dart';
import 'package:freelexity/widgets/home/warm_start.dart';

import '../../helpers/google/fake_google_browser.dart';

void main() {
  testWidgets('opens Google once and never searches', (tester) async {
    final browser = FakeGoogleBrowser();
    sharedGoogleSearch = browser.service;

    await tester.pumpWidget(const WarmStart(child: SizedBox()));
    await tester.pumpWidget(const WarmStart(key: Key('b'), child: SizedBox()));

    expect(browser.opened, [googleStartPage]);
  });

  testWidgets('gives the model back when memory gets short', (tester) async {
    await tester.pumpWidget(const WarmStart(child: SizedBox()));
    var changes = 0;
    OnDeviceModelHost.instance.addListener(() => changes++);

    tester.binding.handleMemoryPressure();
    await tester.pump();

    expect(changes, 1);
  });
}
