import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/search/search_app_bar.dart';
import 'package:iconsax/iconsax.dart';

void main() {
  testWidgets('shows the app name in Raleway', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(appBar: SearchAppBar(onSharePressed: (_) {})),
      ),
    );

    final title = tester.widget<Text>(find.text('Freelexity'));
    expect(title.style?.fontFamily, 'Raleway');
    expect(title.style?.fontWeight, FontWeight.bold);
  });

  testWidgets('calls onSharePressed from the share button', (tester) async {
    final shares = <Rect>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(appBar: SearchAppBar(onSharePressed: shares.add)),
      ),
    );

    await tester.tap(find.byIcon(Iconsax.export));

    // The iPad points its share sheet at the button.
    expect(shares, [tester.getRect(find.byType(IconButton))]);
  });

  test('is as tall as a standard toolbar', () {
    expect(
      SearchAppBar(onSharePressed: (_) {}).preferredSize,
      const Size.fromHeight(kToolbarHeight),
    );
  });
}
