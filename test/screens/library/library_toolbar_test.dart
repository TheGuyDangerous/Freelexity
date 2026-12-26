import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/library/library_screen.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/library/library_page.dart';

void main() {
  setUp(fillLibrary);

  testWidgets('the statistics sheet counts saved and history items', (
    tester,
  ) async {
    await pumpLibrary(tester);

    await tester.tap(find.byIcon(Iconsax.chart));
    await tester.pumpAndSettle();

    expect(find.text('Library Statistics'), findsOneWidget);
    String valueOf(String label) {
      final row = find
          .ancestor(of: find.text(label), matching: find.byType(Row))
          .first;
      return tester
          .widgetList<Text>(
            find.descendant(of: row, matching: find.byType(Text)),
          )
          .last
          .data!;
    }

    expect(valueOf('Total Items'), '3');
    expect(valueOf('Saved Threads'), '1');
    expect(valueOf('History Items'), '2');
  });

  testWidgets('filter and export say they are coming soon', (tester) async {
    await pumpLibrary(tester);

    await tester.tap(find.byIcon(Iconsax.filter));
    await tester.pump();
    expect(find.text('Filter options coming soon'), findsOneWidget);

    ScaffoldMessenger.of(tester.element(find.byType(LibraryScreen)))
        .removeCurrentSnackBar();
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Iconsax.export_1));
    await tester.pump();
    expect(find.text('Export/Import options coming soon'), findsOneWidget);
  });

  testWidgets('the statistics sheet counts in French', (tester) async {
    await pumpLibrary(tester, locale: const Locale('fr'));

    await tester.tap(find.byIcon(Iconsax.chart));
    await tester.pumpAndSettle();

    expect(find.text('Statistiques de la bibliothèque'), findsOneWidget);
    expect(find.text('Éléments au total'), findsOneWidget);
    expect(find.text('Fils enregistrés'), findsOneWidget);
    expect(find.text("Recherches dans l'historique"), findsOneWidget);
  });

  testWidgets('says the filter is coming soon in Hindi', (tester) async {
    await pumpLibrary(tester, locale: const Locale('hi'));

    await tester.tap(find.byIcon(Iconsax.filter));
    await tester.pump();

    expect(find.text('फ़िल्टर जल्द ही आएँगे'), findsOneWidget);
  });
}
