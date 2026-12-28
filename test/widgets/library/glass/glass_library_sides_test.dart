import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/common/glass/glass_button_bar.dart';
import 'package:freelexity/widgets/library/glass/glass_history_row.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/library/glass_library_page.dart';

void main() {
  testWidgets('rows and buttons stay beside the camera in landscape', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(932, 430)
      ..padding = const FakeViewPadding(left: 59, right: 59);
    addTearDown(tester.view.reset);
    await GlassLibraryPage().open(tester);

    final row = tester.getRect(find.byType(GlassHistoryRow).first);
    expect(row.left, 59 + 16);
    expect(row.right, 932 - 59 - 16);
    expect(tester.getRect(find.byType(GlassButtonBar)).right, row.right);
  });
}
