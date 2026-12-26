import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/quick_actions/quick_action_router.dart';

import '../helpers/platform/android_sources.dart';

void main() {
  final uris = kotlinConstants('$widgetSources/QuickActionUris.kt');

  test('launches the app with the URI QuickActionRouter gives each action', () {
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

  test('opens the running MainActivity instead of a second copy', () {
    final source = readSource('$widgetSources/QuickActionUris.kt');
    final launch = RegExp(r'fun launch\([\s\S]*?\n    \}')
        .firstMatch(source)
        ?.group(0);

    expect(launch, isNotNull);
    expect(
      launch,
      contains('action = HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION'),
    );
    expect(launch, contains('Intent(context, MainActivity::class.java)'));
    expect(
      launch,
      contains(
        'flags = Intent.FLAG_ACTIVITY_CLEAR_TOP or '
        'Intent.FLAG_ACTIVITY_SINGLE_TOP',
      ),
    );
    expect(launch, contains('PendingIntent.FLAG_IMMUTABLE'));
  });
}
