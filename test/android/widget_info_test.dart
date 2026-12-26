import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../helpers/platform/android_sources.dart';

void main() {
  for (final name in ['widget_search_bar', 'widget_quick_actions']) {
    test('$name has a layout, a preview for the picker and no polling', () {
      final info = readSource('$androidMain/res/xml/${name}_info.xml');

      expect(info, contains('android:initialLayout="@layout/$name"'));
      expect(info, contains('android:previewLayout="@layout/$name"'));
      expect(
        info,
        contains('android:previewImage="@drawable/${name}_preview"'),
      );
      expect(info, contains('android:updatePeriodMillis="0"'));
      expect(
        info,
        contains('android:resizeMode="horizontal|vertical"'),
        reason: 'both widgets come in more than one size',
      );
      expect(File('$androidMain/res/layout/$name.xml').existsSync(), isTrue);
      expect(
        File('$androidMain/res/drawable-nodpi/${name}_preview.png')
            .existsSync(),
        isTrue,
      );
    });
  }
}
