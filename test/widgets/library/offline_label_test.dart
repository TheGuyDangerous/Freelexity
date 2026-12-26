import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:freelexity/widgets/library/offline_label.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n.dart';

Future<void> pumpLabel(WidgetTester tester, {required bool isDarkMode}) async {
  SharedPreferences.setMockInitialValues({'isDarkMode': isDarkMode});
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const MaterialApp(
        home: Scaffold(body: Center(child: OfflineLabel())),
      ),
    ),
  );
  // Let ThemeProvider finish reading its saved settings.
  await tester.pump();
}

BoxDecoration decoration(WidgetTester tester) {
  final container = tester.widget<Container>(
    find.descendant(
      of: find.byType(OfflineLabel),
      matching: find.byType(Container),
    ),
  );
  return container.decoration! as BoxDecoration;
}

void main() {
  testWidgets('uses green on dark green in dark mode', (tester) async {
    await pumpLabel(tester, isDarkMode: true);

    expect(find.text('Offline'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('Offline')).style?.color,
      const Color.fromRGBO(168, 221, 32, 1),
    );
    expect(decoration(tester).color, const Color.fromRGBO(28, 36, 31, 1));
    expect(
      (decoration(tester).border! as Border).top.color,
      const Color.fromRGBO(70, 92, 30, 1),
    );
  });

  testWidgets('uses dark text on beige in light mode', (tester) async {
    await pumpLabel(tester, isDarkMode: false);

    expect(
      tester.widget<Text>(find.text('Offline')).style?.color,
      const Color.fromRGBO(28, 36, 31, 1),
    );
    expect(decoration(tester).color, const Color.fromRGBO(245, 245, 220, 1));
    expect(
      (decoration(tester).border! as Border).top.color,
      const Color.fromRGBO(192, 192, 168, 1),
    );
  });

  testWidgets('says offline in French', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: localizedApp(
          locale: const Locale('fr'),
          home: const Scaffold(body: Center(child: OfflineLabel())),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Hors ligne'), findsOneWidget);
  });
}
