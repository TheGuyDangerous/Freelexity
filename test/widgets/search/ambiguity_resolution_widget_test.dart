import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/ambiguity_detection_model.dart';
import 'package:freelexity/models/disambiguation_option_model.dart';
import 'package:freelexity/widgets/search/ambiguity_resolution_widget.dart';

import '../../helpers/l10n.dart';

const animal = DisambiguationOption(
  id: 'animal',
  displayText: 'Jaguar (animal)',
  description: 'The big cat of the Americas',
  context: 'wildlife',
  enhancedQuery: 'jaguar animal top speed',
);

const car = DisambiguationOption(
  id: 'car',
  displayText: 'Jaguar Cars',
  description: '',
  context: 'automotive',
  enhancedQuery: 'Jaguar car top speed',
);

void main() {
  late List<DisambiguationOption> selected;
  late int continued;

  setUp(() {
    selected = [];
    continued = 0;
  });

  Future<void> pumpOptions(
    WidgetTester tester,
    List<DisambiguationOption> options,
  ) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AmbiguityResolutionWidget(
            ambiguityResult: const AmbiguityDetectionResult(
              isAmbiguous: true,
              confidenceScore: 0.9,
              ambiguityType: 'homonym',
              originalQuery: 'jaguar speed',
            ),
            options: options,
            onOptionSelected: selected.add,
            onContinueWithOriginal: () => continued++,
          ),
        ),
      ),
    );
  }

  testWidgets('asks which meaning was intended', (tester) async {
    await pumpOptions(tester, [animal, car]);

    expect(
      find.text('Your query could have multiple meanings'),
      findsOneWidget,
    );
    expect(find.text('Did you mean:'), findsOneWidget);
    expect(find.text('Continue with original search'), findsOneWidget);
  });

  testWidgets('lists every option, with its description when it has one', (
    tester,
  ) async {
    await pumpOptions(tester, [animal, car]);

    expect(find.text('Jaguar (animal)'), findsOneWidget);
    expect(find.text('The big cat of the Americas'), findsOneWidget);
    expect(find.text('Jaguar Cars'), findsOneWidget);

    final carTile = find
        .ancestor(of: find.text('Jaguar Cars'), matching: find.byType(Column))
        .first;
    expect(
      find.descendant(of: carTile, matching: find.byType(Text)),
      findsOneWidget,
    );
  });

  testWidgets('reports the option that was tapped', (tester) async {
    await pumpOptions(tester, [animal, car]);

    await tester.tap(find.text('Jaguar Cars'));

    expect(selected, [car]);
    expect(continued, 0);
  });

  testWidgets('can continue with the original query', (tester) async {
    await pumpOptions(tester, [animal, car]);

    await tester.tap(find.text('Continue with original search'));

    expect(continued, 1);
    expect(selected, isEmpty);
  });

  testWidgets('still offers the original query without options', (
    tester,
  ) async {
    await pumpOptions(tester, []);

    expect(find.text('Continue with original search'), findsOneWidget);
    expect(find.byType(InkWell), findsOneWidget);
  });

  testWidgets('asks what the query meant in French', (tester) async {
    usePhoneSize(tester);
    await tester.pumpWidget(
      localizedApp(
        locale: const Locale('fr'),
        home: Scaffold(
          body: AmbiguityResolutionWidget(
            ambiguityResult: const AmbiguityDetectionResult(
              isAmbiguous: true,
              confidenceScore: 0.9,
              ambiguityType: 'homonym',
              originalQuery: 'jaguar',
            ),
            options: const [animal, car],
            onOptionSelected: selected.add,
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
