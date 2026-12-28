import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/common/glass/native_part.dart';
import 'package:freelexity/widgets/search/search_app_bar.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/glass/fake_glass.dart';
import '../../helpers/l10n/l10n.dart';

void main() {
  testWidgets('the share button is glass and says what it does', (
    tester,
  ) async {
    final glass = FakeGlass();
    final shares = <Rect>[];
    await tester.pumpWidget(
      localizedApp(
        home: Scaffold(appBar: SearchAppBar(onSharePressed: shares.add)),
      ),
    );
    await tester.pump();

    expect(glass.look('button')['icon'], Iconsax.export.codePoint);
    expect(glass.look('button')['label'], 'Share the app');
    await glass.change('button', null);
    expect(shares, [tester.getRect(find.byType(NativePart))]);
  });
}
