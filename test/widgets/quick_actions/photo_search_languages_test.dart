import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/quick_actions/quick_action_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/home_widget/quick_action_page.dart';
import '../../helpers/photo/fake_image_search.dart';
import '../../helpers/photo/fake_photo_picker.dart';

void main() {
  setUpQuickActionPage();

  testWidgets('asks for a Groq key in Spanish', (tester) async {
    await pumpSearch(
      tester,
      locale: const Locale('es'),
      imageSearch: fakeImageSearch(
        picker: FakePhotoPicker(image: testPhoto),
        describer: fakeDescriber(apiKey: null),
      ),
    );

    await send(tester, QuickAction.camera);

    expect(
      find.text(
        'Para buscar con una foto, añade una clave de API de Claude o Groq '
        'en Ajustes o elige para los resúmenes un servidor local con un '
        'modelo que entienda imágenes.',
      ),
      findsOneWidget,
    );
    await dismissSnackBars(tester);
  });

  testWidgets('says in French why Groq could not read the photo', (
    tester,
  ) async {
    await pumpSearch(
      tester,
      locale: const Locale('fr'),
      imageSearch: fakeImageSearch(describer: fakeDescriber(status: 401)),
    );

    await send(tester, QuickAction.gallery);
    await tester.pumpAndSettle();

    expect(
      find.text(
        "Groq a refusé votre clé d'API. Vérifiez-la dans les paramètres.",
      ),
      findsOneWidget,
    );
    await dismissSnackBars(tester);
  });

  testWidgets('looks at the photo in Hindi', (tester) async {
    final groqAnswer = Completer<void>();
    await pumpSearch(
      tester,
      locale: const Locale('hi'),
      imageSearch: fakeImageSearch(
        picker: FakePhotoPicker(image: testPhoto),
        describer: fakeDescriber(hold: groqAnswer.future),
      ),
    );

    await send(tester, QuickAction.gallery);

    expect(find.text('आपकी फ़ोटो देखी जा रही है...'), findsOneWidget);
    groqAnswer.complete();
    await tester.pumpAndSettle();
    expect(queries, ['Golden Gate Bridge history']);
  });
}
