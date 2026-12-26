import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search_service.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

Future<BuildContext> openLoadingScreen(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const Text('loading')),
          ),
          child: const Text('home'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('home'));
  await tester.pumpAndSettle();
  return tester.element(find.text('loading'));
}

Future<Map<String, dynamic>?> searchFromLoadingScreen(
  WidgetTester tester,
  SearchService service,
  BuildContext context, {
  String query = 'flutter',
  http.Client? client,
}) async {
  final result = await tester.runAsync(() async {
    Future<Map<String, dynamic>?> perform() =>
        service.performSearch(context, query);
    final result = await (client == null
        ? perform()
        : http.runWithClient(perform, () => client));
    if (context.mounted && result == null) {
      expect(
        ModalRoute.of(context)!.isCurrent,
        isTrue,
        reason: 'performSearch leaves the screens to its caller',
      );
      Navigator.of(context).pop();
    }
    return result;
  });
  await tester.pumpAndSettle();
  return result;
}

void expectBackHome() {
  expect(find.text('loading'), findsNothing);
  expect(
    find.text('home'),
    findsOneWidget,
    reason: 'only the loading screen closes, not the screen below it',
  );
}
