import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/thread/summary_card.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/l10n/l10n.dart';

Widget card({required bool isSpeaking, void Function(String)? onSpeakPressed}) {
  return MaterialApp(
    home: Scaffold(
      body: SummaryCard(
        summary: 'Jaguars are big cats native to the Americas.',
        isSpeaking: isSpeaking,
        onSpeakPressed: onSpeakPressed ?? (_) {},
      ),
    ),
  );
}

void main() {
  testWidgets('shows the answer heading and the summary', (tester) async {
    await tester.pumpWidget(card(isSpeaking: false));

    expect(find.text('Answer'), findsOneWidget);
    expect(
      find.text('Jaguars are big cats native to the Americas.'),
      findsOneWidget,
    );
  });

  testWidgets('offers to speak while silent and to stop while speaking', (
    tester,
  ) async {
    await tester.pumpWidget(card(isSpeaking: false));
    expect(find.byIcon(Iconsax.volume_high), findsOneWidget);
    expect(find.byIcon(Iconsax.volume_slash), findsNothing);

    await tester.pumpWidget(card(isSpeaking: true));
    expect(find.byIcon(Iconsax.volume_slash), findsOneWidget);
    expect(find.byIcon(Iconsax.volume_high), findsNothing);
  });

  testWidgets('passes the summary to onSpeakPressed', (tester) async {
    final spoken = <String>[];
    await tester.pumpWidget(
      card(isSpeaking: false, onSpeakPressed: spoken.add),
    );

    await tester.tap(find.byType(IconButton));

    expect(spoken, ['Jaguars are big cats native to the Americas.']);
  });

  testWidgets('shows the answer heading in Spanish', (tester) async {
    await tester.pumpWidget(
      localizedApp(
        locale: const Locale('es'),
        home: Scaffold(
          body: SummaryCard(
            summary: 'Resumen',
            isSpeaking: false,
            onSpeakPressed: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('Respuesta'), findsOneWidget);
    expect(find.text('Answer'), findsNothing);
  });
}
