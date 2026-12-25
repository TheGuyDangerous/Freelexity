import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/search/search_app_bar.dart';
import 'package:iconsax/iconsax.dart';

void main() {
  testWidgets('shows the app name in Raleway', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(appBar: SearchAppBar(onSharePressed: () {})),
    ));

    final title = tester.widget<Text>(find.text('Freelexity'));
    expect(title.style?.fontFamily, 'Raleway');
    expect(title.style?.fontWeight, FontWeight.bold);
  });

  testWidgets('calls onSharePressed from the share button', (tester) async {
    var shares = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(appBar: SearchAppBar(onSharePressed: () => shares++)),
    ));

    await tester.tap(find.byIcon(Iconsax.export));

    expect(shares, 1);
  });

  test('is as tall as a standard toolbar', () {
    expect(SearchAppBar(onSharePressed: () {}).preferredSize,
        const Size.fromHeight(kToolbarHeight));
  });
}
