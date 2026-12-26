import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/thread_section.dart';
import 'package:freelexity/widgets/thread/answer/summary_card.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/l10n/l10n.dart';

Widget card({
  required bool isSpeaking,
  void Function(String)? onSpeakPressed,
  String summary = 'Jaguars are big cats native to the Americas.',
  Locale locale = const Locale('en'),
}) {
  return localizedApp(
    locale: locale,
    home: Scaffold(
      body: SummaryCard(
        section: ThreadSection(query: 'jaguar', summary: summary),
        isSpeaking: isSpeaking,
        onRetry: () {},
        onContinue: () {},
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
      card(isSpeaking: false, locale: const Locale('es')),
    );

    expect(find.text('Respuesta'), findsOneWidget);
    expect(find.text('Answer'), findsNothing);
  });

  testWidgets('shows headings, lists and bold text instead of marks', (
    tester,
  ) async {
    await tester.pumpWidget(
      card(
        isSpeaking: false,
        summary: '## Habitat\n\n- **Forests** near water',
      ),
    );

    expect(find.text('Habitat'), findsOneWidget);
    expect(find.text('Forests near water'), findsOneWidget);
  });
}
