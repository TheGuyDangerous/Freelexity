import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';

import '../../l10n/l10n.dart';

/// What the Android home screen widgets show: the app's colours and the
/// app's language.
///
/// The widgets are drawn by the launcher from Android resources, which only
/// know the phone's dark mode and language. With this the widget providers
/// (`widgets/WidgetLook.kt`) follow the theme, accent colour and language
/// picked in the app instead.
@immutable
class HomeWidgetLook {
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

  /// The look of [theme] (the app's theme) with [l10n]'s texts.
  ///
  /// The widgets' backgrounds come in a dark and a light set of Android
  /// colours ([widgetColorRoles] for the app's default blue accent), picked
  /// by [dark]. Their icons and texts take the app's own colours.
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

  final bool dark;
  final Color onSurface;
  final Color onSurfaceVariant;
  final String searchHint;
  final String camera;
  final String gallery;
  final String voice;
  final String text;

  // Keys the Kotlin side reads; see WidgetLook.kt.
  static const String darkKey = 'widget_dark';
  static const String onSurfaceKey = 'widget_on_surface';
  static const String onSurfaceVariantKey = 'widget_on_surface_variant';
  static const String searchHintKey = 'widget_text_search_hint';
  static const String cameraKey = 'widget_text_camera';
  static const String galleryKey = 'widget_text_gallery';
  static const String voiceKey = 'widget_text_voice';
  static const String textKey = 'widget_text_text';

  /// The values to save, as strings: colours as `#AARRGGBB`, which
  /// Android's `Color.parseColor` reads.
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

/// The scheme roles of the widgets' Android colours
/// (res/values/widget_colors.xml), by colour name.
Map<String, Color> widgetColorRoles(ColorScheme scheme) => {
      'widget_surface': scheme.surfaceContainer,
      'widget_button': scheme.surfaceContainerHighest,
      'widget_button_pressed': Color.alphaBlend(
          scheme.onSurface.withValues(alpha: 0.07),
          scheme.surfaceContainerHighest),
      'widget_voice_button': scheme.secondaryContainer,
      'widget_on_surface': scheme.onSurface,
      'widget_on_surface_variant': scheme.onSurfaceVariant,
    };

/// Saves the [HomeWidgetLook] where the widget providers read it and asks
/// the widgets on the home screen to redraw.
class HomeWidgetSync {
  /// The Android widget providers, as `home_widget` wants their names.
  static const List<String> androidProviders = [
    'com.sannidhya.freelexity.widgets.SearchBarWidgetProvider',
    'com.sannidhya.freelexity.widgets.QuickActionsWidgetProvider',
  ];

  HomeWidgetLook? _applied;

  /// Applies [look] unless it is the one applied last.
  Future<void> apply(HomeWidgetLook look) async {
    if (look == _applied) return;
    _applied = look;
    try {
      for (final MapEntry(:key, :value) in look.toWidgetData().entries) {
        await HomeWidget.saveWidgetData<String>(key, value);
      }
      for (final provider in androidProviders) {
        await HomeWidget.updateWidget(qualifiedAndroidName: provider);
      }
    } on MissingPluginException {
      // No home screen widgets here (tests, other platforms).
    } on PlatformException catch (e) {
      debugPrint('Could not update the home screen widgets: $e');
      _applied = null;
    }
  }
}
