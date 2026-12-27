import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/thread/images/image_placeholder.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/thread/image_section_page.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('swaps an image that fails to load for a placeholder', (
    tester,
  ) async {
    await pumpImages(tester, [image('a'), image('b')]);
    await tester.pumpAndSettle();

    expect(find.byType(ImagePlaceholder), findsNWidgets(2));
  });
}
