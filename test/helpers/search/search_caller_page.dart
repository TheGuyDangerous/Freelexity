import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/search_service.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

Future<BuildContext> openSearchCaller(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => const Text('caller'))),
          child: const Text('home'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('home'));
  await tester.pumpAndSettle();
  return tester.element(find.text('caller'));
}

Future<Map<String, dynamic>?> searchFromCaller(
  WidgetTester tester,
  SearchService service,
  BuildContext context, {
  String query = 'flutter',
  http.Client? client,
}) async {
  Object? failure;
  final result = await tester.runAsync(() async {
    Future<Map<String, dynamic>?> perform() =>
        service.performSearch(context, query);
    try {
      return await (client == null
          ? perform()
          : http.runWithClient(perform, () => client));
    } catch (e) {
      failure = e;
      return null;
    }
  });
  if (failure != null) throw failure!;
  return result;
}
