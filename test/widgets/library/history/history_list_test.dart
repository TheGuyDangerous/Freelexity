import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/utils/format/date_formatter.dart';
import 'package:freelexity/widgets/library/offline_label.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/library/history_page.dart';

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

  testWidgets('shows a summary without its Markdown marks', (tester) async {
    await pumpHistory(tester, [
      {...historyItem, 'summary': '## Jaguars\n\nThey are **big** cats [1].'},
    ]);

    expect(find.text('Jaguars. They are big cats.'), findsOneWidget);
  });

  testWidgets('fills in a missing query and summary', (tester) async {
    await pumpHistory(tester, [
      {'timestamp': '2024-11-01T12:00:00.000'},
    ]);

    expect(find.text('No query'), findsOneWidget);
    expect(find.text('No summary available'), findsOneWidget);
  });
}
