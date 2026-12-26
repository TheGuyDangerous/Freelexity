import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';

@immutable
class HomeWidgetLook {
  static const String darkKey = 'widget_dark';
  static const String onSurfaceKey = 'widget_on_surface';
  static const String onSurfaceVariantKey = 'widget_on_surface_variant';
  static const String searchHintKey = 'widget_text_search_hint';
  static const String cameraKey = 'widget_text_camera';
  static const String galleryKey = 'widget_text_gallery';
  static const String voiceKey = 'widget_text_voice';
  static const String textKey = 'widget_text_text';

  final bool dark;
  final Color onSurface;
  final Color onSurfaceVariant;
  final String searchHint;
  final String camera;
  final String gallery;
  final String voice;
  final String text;

  const HomeWidgetLook({
    required this.dark,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.searchHint,
    required this.camera,
    required this.gallery,
    required this.voice,
    required this.text,
  });

  factory HomeWidgetLook.from(ThemeData theme, AppLocalizations l10n) {
    final scheme = theme.colorScheme;
    return HomeWidgetLook(
      dark: theme.brightness == Brightness.dark,
      onSurface: scheme.onSurface,
      onSurfaceVariant: scheme.onSurfaceVariant,
      searchHint: l10n.searchHint,
      camera: l10n.photoSearchCamera,
      gallery: l10n.photoSearchGallery,
      voice: l10n.searchByVoice,
      text: l10n.searchTypeQuestion,
    );
  }

  Map<String, String> toWidgetData() => {
    darkKey: '$dark',
    onSurfaceKey: hex(onSurface),
    onSurfaceVariantKey: hex(onSurfaceVariant),
    searchHintKey: searchHint,
    cameraKey: camera,
    galleryKey: gallery,
    voiceKey: voice,
    textKey: text,
  };

  static String hex(Color color) =>
      '#${color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}';

  @override
  bool operator ==(Object other) =>
      other is HomeWidgetLook &&
      mapEquals(other.toWidgetData(), toWidgetData());

  @override
  int get hashCode => Object.hashAll(toWidgetData().values);
}
