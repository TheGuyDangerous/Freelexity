import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/library/history_page.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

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
