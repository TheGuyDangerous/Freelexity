import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/quick_actions/quick_action_router.dart';

void main() {
  group('QuickActionRouter.parse', () {
    test('reads the URIs the Android widgets launch the app with', () {
      expect(
        QuickActionRouter.parse(Uri.parse('freelexity://search?focus=1')),
        QuickAction.search,
      );
      expect(
        QuickActionRouter.parse(Uri.parse('freelexity://voice')),
        QuickAction.voice,
      );
      expect(
        QuickActionRouter.parse(Uri.parse('freelexity://camera')),
        QuickAction.camera,
      );
      expect(
        QuickActionRouter.parse(Uri.parse('freelexity://gallery')),
        QuickAction.gallery,
      );
    });

    test('ignores case, a trailing slash and extra query parameters', () {
      expect(
        QuickActionRouter.parse(Uri.parse('FREELEXITY://Voice/')),
        QuickAction.voice,
      );
      expect(
        QuickActionRouter.parse(Uri.parse('freelexity://camera?source=widget')),
        QuickAction.camera,
      );
      expect(
        QuickActionRouter.parse(Uri.parse('freelexity://search')),
        QuickAction.search,
      );
    });

    test('returns null for URIs that are not quick actions', () {
      for (final uri in [
        'https://search?focus=1',
        'https://freelexity.app/voice',
        'homewidget://camera',
        'freelexity://settings',
        'freelexity://',
        'freelexity:voice',
        '',
      ]) {
        expect(QuickActionRouter.parse(Uri.parse(uri)), isNull, reason: uri);
      }
    });
  });

  group('QuickActionRouter.uriFor', () {
    test('gives every action a freelexity:// URI that parses back to it', () {
      for (final action in QuickAction.values) {
        final uri = QuickActionRouter.uriFor(action);
        expect(uri.scheme, 'freelexity');
        expect(QuickActionRouter.parse(uri), action, reason: '$uri');
      }
    });

    test('focuses the search field for the search action', () {
      expect(
        QuickActionRouter.uriFor(QuickAction.search).toString(),
        'freelexity://search?focus=1',
      );
    });

    test('gives every action its own URI', () {
      final uris = QuickAction.values.map(QuickActionRouter.uriFor).toSet();
      expect(uris, hasLength(QuickAction.values.length));
    });
  });
}
