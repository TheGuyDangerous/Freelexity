import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/quick_actions/home_widget_look.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/home_widget/home_widget_theme.dart';
import '../../helpers/l10n/l10n.dart';

void main() {
  test('takes the app theme and the app language', () {
    final look = HomeWidgetLook.from(theme(Brightness.light), stringsFor('es'));

    expect(look.toWidgetData(), {
      'widget_dark': 'false',
      'widget_on_surface': '#FF191C20',
      'widget_on_surface_variant': '#FF43474E',
      'widget_text_search_hint': 'Pregunta lo que quieras...',
      'widget_text_camera': 'Buscar con la cámara',
      'widget_text_gallery': 'Buscar con una foto',
      'widget_text_voice': stringsFor('es').searchByVoice,
      'widget_text_text': 'Escribir una pregunta',
    });
  });

  test('changes with the theme, the accent colour and the language', () {
    final light = HomeWidgetLook.from(
      theme(Brightness.light),
      stringsFor('en'),
    );

    expect(
      HomeWidgetLook.from(theme(Brightness.light), stringsFor('en')),
      light,
    );
    expect(
      HomeWidgetLook.from(theme(Brightness.dark), stringsFor('en')).dark,
      isTrue,
    );
    expect(
      HomeWidgetLook.from(
        theme(Brightness.light, Colors.red),
        stringsFor('en'),
      ),
      isNot(light),
    );
    expect(
      HomeWidgetLook.from(theme(Brightness.light), stringsFor('hi')),
      isNot(light),
    );
  });
}
