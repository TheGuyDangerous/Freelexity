import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:freelexity/widgets/library/history_list.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';

final savedItem = <String, dynamic>{
  'query': 'Saved jaguar thread',
  'summary': 'Jaguars are big cats.',
  'timestamp': '2024-12-10T09:05:00.000',
  'isSaved': true,
  'path': '/threads/jaguar.json',
};

final historyItem = <String, dynamic>{
  'query': 'MIT ranking',
  'summary': 'MIT ranks first.',
  'timestamp': '2024-11-01T12:00:00.000',
  'isSaved': false,
};

class Harness extends StatefulWidget {
  const Harness({super.key, required this.items});

  final List<Map<String, dynamic>> items;

  @override
  State<Harness> createState() => HarnessState();
}

class HarnessState extends State<Harness> {
  late final items = [...widget.items];
  final deleted = <int>[];
  final tapped = <Map<String, dynamic>>[];
  int clearAllCount = 0;

  @override
  Widget build(BuildContext context) {
    return HistoryList(
      searchHistory: items,
      onDeleteItem: (index) => setState(() {
        deleted.add(index);
        items.removeAt(index);
      }),
      onClearAll: () => clearAllCount++,
      onItemTap: tapped.add,
    );
  }
}

Future<HarnessState> pumpHistory(
  WidgetTester tester,
  List<Map<String, dynamic>> items, {
  Locale locale = const Locale('en'),
}) async {
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: localizedApp(
        locale: locale,
        home: Scaffold(body: Harness(items: items)),
      ),
    ),
  );
  await tester.pump();
  return tester.state<HarnessState>(find.byType(Harness));
}
