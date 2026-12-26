import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/search/ambiguity_resolution_widget.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/jaguar_options.dart';
import '../../helpers/l10n.dart';

void main() {
  testWidgets('asks what the query meant in French', (tester) async {
    var continued = 0;
    usePhoneSize(tester);
    await tester.pumpWidget(
      localizedApp(
        locale: const Locale('fr'),
        home: Scaffold(
          body: AmbiguityResolutionWidget(
            ambiguityResult: ambiguousJaguarSpeed,
            options: const [animal, car],
            onOptionSelected: (_) {},
            onContinueWithOriginal: () => continued++,
          ),
        ),
      ),
    );

    expect(
      find.text('Votre recherche peut avoir plusieurs sens'),
      findsOneWidget,
    );
    expect(find.text('Vouliez-vous dire\u00A0:'), findsOneWidget);
    await tester.tap(find.text("Continuer avec la recherche d'origine"));
    expect(continued, 1);
    expect(tester.takeException(), isNull);
  });
}
