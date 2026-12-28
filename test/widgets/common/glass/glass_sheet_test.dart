import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/common/glass/show_glass_sheet.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app/themed_app.dart';
import '../../../helpers/glass/fake_glass.dart';

void main() {
  late FakeGlass glass;
  setUp(() => glass = FakeGlass());

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(themedApp(const Scaffold(body: Text('Page'))));
    showGlassSheet<void>(
      context: tester.element(find.text('Page')),
      child: const Text('Details'),
    ).ignore();
    await tester.pumpAndSettle();
  }

  testWidgets('a sheet floats on glass above the page', (tester) async {
    await open(tester);

    expect(find.text('Details'), findsOneWidget);
    expect(glass.count('create'), 1);
    expect(glass.look('surface')['radius'], isNotNull);
  });

  testWidgets('pulling the sheet down closes it', (tester) async {
    await open(tester);
    await tester.fling(find.text('Details'), const Offset(0, 300), 1500);
    await tester.pumpAndSettle();

    expect(find.text('Details'), findsNothing);
  });

  testWidgets('VoiceOver can close the sheet at its handle', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    tester.semantics.tap(find.semantics.byLabel('Dismiss').last);
    await tester.pumpAndSettle();

    expect(find.text('Details'), findsNothing);
    semantics.dispose();
  });
}
