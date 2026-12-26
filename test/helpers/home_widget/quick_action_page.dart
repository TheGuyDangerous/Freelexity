import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/photo/image_search_service.dart';
import 'package:freelexity/services/quick_actions/quick_action_router.dart';
import 'package:freelexity/widgets/quick_actions/quick_action_host.dart';
import 'package:freelexity/widgets/quick_actions/quick_action_listener.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'fake_quick_action_source.dart';

late FakeQuickActionSource source;
late FocusNode focusNode;
late List<String> voiceStarts;
late List<String> queries;

void setUpQuickActionPage() {
  setUp(() {
    source = FakeQuickActionSource();
    focusNode = FocusNode();
    voiceStarts = [];
    queries = [];
  });
  tearDown(() => focusNode.dispose());
}

Future<void> pumpSearch(
  WidgetTester tester, {
  required ImageSearchService imageSearch,
  Locale? locale,
}) async {
  await tester.pumpWidget(
    localizedApp(
      locale: locale ?? const Locale('en'),
      home: QuickActionHost(
        source: source,
        imageSearch: imageSearch,
        child: Scaffold(
          body: QuickActionListener(
            onFocusSearch: focusNode.requestFocus,
            onStartVoice: () => voiceStarts.add('voice'),
            onQuery: queries.add,
            child: TextField(focusNode: focusNode),
          ),
        ),
      ),
    ),
  );
}

Future<void> send(WidgetTester tester, QuickAction action) async {
  source.send(action);
  await tester.pump();
  await tester.pump();
  await tester.pump();
}

Future<void> dismissSnackBars(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pump(const Duration(seconds: 1));
}
