import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/search/search_bar_page.dart';

void main() {
  testWidgets('asks for a question in English', (tester) async {
    final bar = SearchBarPage(tester);
    await bar.show();

    expect(find.text('Ask anything...'), findsOneWidget);
  });

  testWidgets('asks for a question in the app language', (tester) async {
    final bar = SearchBarPage(tester);
    for (final (language, hint) in [
      ('es', 'Pregunta lo que quieras...'),
      ('fr', 'Posez votre question...'),
      ('hi', 'कुछ भी पूछें...'),
    ]) {
      await bar.show(locale: Locale(language));

      expect(find.text(hint), findsOneWidget, reason: language);
    }
  });

  testWidgets('names its buttons in the app language', (tester) async {
    final bar = SearchBarPage(tester);
    await bar.show(locale: const Locale('es'));
    expect(find.byTooltip('Buscar por voz'), findsOneWidget);

    await bar.show(locale: const Locale('es'), isListening: true);
    expect(find.byTooltip('Dejar de escuchar'), findsOneWidget);

    bar.controller.text = 'quién';
    await tester.pump();
    expect(find.byTooltip('Buscar'), findsOneWidget);

    bar.controller.clear();
    await bar.show(locale: const Locale('es'), isProcessingVoice: true);
    expect(
      find.bySemanticsLabel('Convirtiendo la voz en texto'),
      findsOneWidget,
    );
  });
}
