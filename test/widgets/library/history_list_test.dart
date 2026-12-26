import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:freelexity/utils/date_formatter.dart';
import 'package:freelexity/widgets/library/history_list.dart';
import 'package:freelexity/widgets/library/offline_label.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n.dart';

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

/// Builds a [HistoryList] whose callbacks behave like the library screen's:
/// deleting an item removes it from the list.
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

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('shows each item\'s query, summary and date', (tester) async {
    await pumpHistory(tester, [savedItem, historyItem]);

    expect(find.text('Saved jaguar thread'), findsOneWidget);
    expect(find.text('Jaguars are big cats.'), findsOneWidget);
    expect(find.text('MIT ranking'), findsOneWidget);
    expect(
      find.text(formatTimestamp('2024-11-01T12:00:00.000', stringsFor('en'))),
      findsOneWidget,
    );
    expect(find.text('Clear All History'), findsOneWidget);
  });

  testWidgets('marks saved threads as offline and bookmarked', (tester) async {
    await pumpHistory(tester, [savedItem, historyItem]);

    expect(find.byType(OfflineLabel), findsOneWidget);
    final savedCard = find.ancestor(
      of: find.text('Saved jaguar thread'),
      matching: find.byType(Card),
    );
    expect(
      find.descendant(of: savedCard, matching: find.byType(OfflineLabel)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: savedCard, matching: find.byIcon(Iconsax.bookmark)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: savedCard, matching: find.byIcon(Iconsax.bookmark_2)),
      findsOneWidget,
    );

    final historyCard = find.ancestor(
      of: find.text('MIT ranking'),
      matching: find.byType(Card),
    );
    expect(
      find.descendant(of: historyCard, matching: find.byIcon(Iconsax.clock)),
      findsOneWidget,
    );
  });

  testWidgets('cuts long summaries to 100 characters', (tester) async {
    final summary = 'a' * 150;
    await pumpHistory(tester, [
      {...historyItem, 'summary': summary},
    ]);

    expect(find.text('${'a' * 100}...'), findsOneWidget);
  });

  testWidgets('fills in a missing query and summary', (tester) async {
    await pumpHistory(tester, [
      {'timestamp': '2024-11-01T12:00:00.000'},
    ]);

    expect(find.text('No query'), findsOneWidget);
    expect(find.text('No summary available'), findsOneWidget);
  });

  testWidgets('shows up to three valid image thumbnails', (tester) async {
    await pumpHistory(tester, [
      {
        ...savedItem,
        'images': [
          {'url': 'https://img.example/1.jpg'},
          {'url': null},
          'not a map',
          {'url': 'https://img.example/2.jpg'},
          {'url': 'https://img.example/3.jpg'},
          {'url': 'https://img.example/4.jpg'},
        ],
      },
    ]);

    final urls = tester
        .widgetList<CachedNetworkImage>(find.byType(CachedNetworkImage))
        .map((image) => image.imageUrl);
    expect(urls, [
      'https://img.example/1.jpg',
      'https://img.example/2.jpg',
      'https://img.example/3.jpg',
    ]);
  });

  testWidgets('shows no thumbnails for an item without images', (tester) async {
    await pumpHistory(tester, [historyItem]);

    expect(find.byType(CachedNetworkImage), findsNothing);
  });

  testWidgets('reports the tapped item', (tester) async {
    final state = await pumpHistory(tester, [savedItem, historyItem]);

    await tester.tap(find.text('MIT ranking'));

    expect(state.tapped, [historyItem]);
  });

  testWidgets('deletes an item with its trash button', (tester) async {
    final state = await pumpHistory(tester, [savedItem, historyItem]);

    await tester.tap(find.widgetWithIcon(IconButton, Iconsax.trash).last);
    await tester.pump();

    expect(state.deleted, [1]);
    expect(find.text('MIT ranking'), findsNothing);
  });

  testWidgets('deletes an item swiped to the left', (tester) async {
    final state = await pumpHistory(tester, [savedItem, historyItem]);

    await tester.drag(find.text('Saved jaguar thread'), const Offset(-600, 0));
    await tester.pumpAndSettle();

    expect(state.deleted, [0]);
    expect(find.text('Saved jaguar thread'), findsNothing);
    expect(find.text('MIT ranking'), findsOneWidget);
  });

  testWidgets('does not delete an item swiped to the right', (tester) async {
    final state = await pumpHistory(tester, [savedItem, historyItem]);

    await tester.drag(find.text('Saved jaguar thread'), const Offset(600, 0));
    await tester.pumpAndSettle();

    expect(state.deleted, isEmpty);
    expect(find.text('Saved jaguar thread'), findsOneWidget);
  });

  testWidgets('Clear All History calls onClearAll', (tester) async {
    final state = await pumpHistory(tester, [savedItem, historyItem]);

    await tester.tap(find.text('Clear All History'));

    expect(state.clearAllCount, 1);
  });

  testWidgets('the bookmark button says whether the item is saved', (
    tester,
  ) async {
    await pumpHistory(tester, [savedItem, historyItem]);

    await tester.tap(find.widgetWithIcon(IconButton, Iconsax.bookmark_2));
    await tester.pump();
    expect(find.text('Removed from saved items'), findsOneWidget);

    ScaffoldMessenger.of(tester.element(find.byType(Harness)))
        .removeCurrentSnackBar();
    await tester.pumpAndSettle();

    final historyCard = find.ancestor(
      of: find.text('MIT ranking'),
      matching: find.byType(Card),
    );
    await tester.tap(
      find.descendant(
        of: historyCard,
        matching: find.widgetWithIcon(IconButton, Iconsax.bookmark),
      ),
    );
    await tester.pump();
    expect(find.text('Added to saved items'), findsOneWidget);
  });

  testWidgets('dates the items in the app language', (tester) async {
    await pumpHistory(tester, [historyItem], locale: const Locale('fr'));

    expect(find.text('1 nov. 2024'), findsOneWidget);
    expect(find.text('Nov 1, 2024'), findsNothing);
  });

  testWidgets('says yesterday in the app language', (tester) async {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    await pumpHistory(tester, [
      {...historyItem, 'timestamp': yesterday.toIso8601String()},
    ], locale: const Locale('hi'));

    expect(find.text('कल'), findsOneWidget);
  });

  testWidgets('says in Spanish what the bookmark did, and fills gaps', (
    tester,
  ) async {
    await pumpHistory(tester, [
      {'timestamp': '2024-11-01T12:00:00.000', 'isSaved': false},
    ], locale: const Locale('es'));

    expect(find.text('Borrar todo el historial'), findsOneWidget);
    expect(find.text('Sin búsqueda'), findsOneWidget);
    expect(find.text('No hay resumen disponible'), findsOneWidget);

    await tester.tap(find.widgetWithIcon(IconButton, Iconsax.bookmark));
    await tester.pump();
    expect(find.text('Añadido a los guardados'), findsOneWidget);
  });
}
