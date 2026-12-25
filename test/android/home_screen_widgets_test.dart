// Checks that the Android home screen widgets and the Dart side agree.
//
// The widgets are native code that the Dart tests cannot run, so this reads
// the Kotlin, the manifest and the resources as text and catches the drift
// that would break a widget silently: a URI the app does not understand, a
// receiver that is not declared, a button id missing from a layout.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/quick_actions/quick_action_router.dart';

const _main = 'android/app/src/main';
const _widgets = '$_main/kotlin/com/sannidhya/freelexity/widgets';

String _read(String path) => File(path).readAsStringSync();

/// `const val NAME = "value"` pairs of a Kotlin file.
Map<String, String> _kotlinConstants(String path) => {
      for (final match
          in RegExp(r'const val (\w+) = "([^"]*)"').allMatches(_read(path)))
        match.group(1)!: match.group(2)!,
    };

/// The `@+id/...` ids a layout declares.
Set<String> _layoutIds(String name) => RegExp(r'android:id="@\+id/(\w+)"')
    .allMatches(_read('$_main/res/layout/$name.xml'))
    .map((match) => match.group(1)!)
    .toSet();

void main() {
  group('QuickActionUris.kt', () {
    final uris = _kotlinConstants('$_widgets/QuickActionUris.kt');

    test('launches the app with the URI QuickActionRouter gives each action',
        () {
      expect(uris, {
        'SEARCH': QuickActionRouter.uriFor(QuickAction.search).toString(),
        'VOICE': QuickActionRouter.uriFor(QuickAction.voice).toString(),
        'CAMERA': QuickActionRouter.uriFor(QuickAction.camera).toString(),
        'GALLERY': QuickActionRouter.uriFor(QuickAction.gallery).toString(),
      });
    });

    test('only uses URIs the router understands', () {
      for (final uri in uris.values) {
        expect(QuickActionRouter.parse(Uri.parse(uri)), isNotNull, reason: uri);
      }
    });
  });

  group('the widget providers', () {
    test('bind every button of the quick actions widget to an action', () {
      final source = _read('$_widgets/QuickActionsWidgetProvider.kt');
      final bindings = {
        for (final match in RegExp(r'R\.id\.(\w+) to QuickActionUris\.(\w+)')
            .allMatches(source))
          match.group(1)!: match.group(2)!,
      };

      expect(bindings, {
        'widget_action_camera': 'CAMERA',
        'widget_action_gallery': 'GALLERY',
        'widget_action_voice': 'VOICE',
        'widget_action_text': 'SEARCH',
      });
      for (final layout in [
        'widget_quick_actions',
        'widget_quick_actions_grid',
      ]) {
        expect(_layoutIds(layout), containsAll(bindings.keys), reason: layout);
      }
    });

    test('bind the search bar to search and its mic to voice', () {
      final source = _read('$_widgets/SearchBarWidgetProvider.kt');

      expect(
          source,
          matches(RegExp(r'R\.id\.widget_search_bar,\s*'
              r'QuickActionUris\.launch\(context, QuickActionUris\.SEARCH\)')));
      expect(
          source,
          matches(RegExp(r'R\.id\.widget_search_voice,\s*'
              r'QuickActionUris\.launch\(context, QuickActionUris\.VOICE\)')));
      expect(_layoutIds('widget_search_bar'),
          containsAll(['widget_search_bar', 'widget_search_voice']));
    });
  });

  group('AndroidManifest.xml', () {
    final manifest = _read('$_main/AndroidManifest.xml');

    for (final (provider, info) in [
      ('SearchBarWidgetProvider', 'widget_search_bar_info'),
      ('QuickActionsWidgetProvider', 'widget_quick_actions_info'),
    ]) {
      test('declares $provider as a widget receiver', () {
        final receiver = RegExp(
          '<receiver\\s+android:name="\\.widgets\\.$provider"'
          r'[\s\S]*?</receiver>',
        ).firstMatch(manifest)?.group(0);

        expect(receiver, isNotNull);
        expect(receiver, contains('android.appwidget.action.APPWIDGET_UPDATE'));
        expect(receiver, contains('android:resource="@xml/$info"'));
        expect(File('$_widgets/$provider.kt').existsSync(), isTrue);
        expect(File('$_main/res/xml/$info.xml').existsSync(), isTrue);
      });
    }

    test('keeps Flutter from pushing widget URIs as routes', () {
      // With Flutter's deep linking on, a tap while the app runs would push
      // "/" (a second splash and home screen) or an unknown "/?focus=1".
      final activity = RegExp(r'<activity[\s\S]*?android:name="\.MainActivity"'
              r'[\s\S]*?</activity>')
          .firstMatch(manifest)
          ?.group(0);

      expect(
          activity,
          matches(RegExp(r'android:name="flutter_deeplinking_enabled"\s*'
              r'android:value="false"')));
    });
  });

  group('appwidget-provider info', () {
    for (final name in ['widget_search_bar', 'widget_quick_actions']) {
      test('$name has a layout, a preview for the picker and no polling', () {
        final info = _read('$_main/res/xml/${name}_info.xml');

        expect(info, contains('android:initialLayout="@layout/$name"'));
        expect(info, contains('android:previewLayout="@layout/$name"'));
        expect(
            info, contains('android:previewImage="@drawable/${name}_preview"'));
        expect(info, contains('android:updatePeriodMillis="0"'));
        expect(File('$_main/res/layout/$name.xml').existsSync(), isTrue);
        expect(
            File('$_main/res/drawable-nodpi/${name}_preview.png').existsSync(),
            isTrue);
      });
    }
  });
}
