import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/app/glass_page_transitions.dart';
import 'package:freelexity/widgets/common/glass/native_part.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/glass/fake_glass.dart';

void main() {
  testWidgets('a page has a layer of its own only while it moves', (
    tester,
  ) async {
    FakeGlass();
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(pageTransitionsTheme: const GlassPageTransitions()),
        home: const Text('first page'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(NativePart), findsNothing);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator
        .push(
          MaterialPageRoute<void>(builder: (_) => const Text('second page')),
        )
        .ignore();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(NativePart), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byType(NativePart), findsNothing);

    navigator.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(NativePart), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('first page'), findsOneWidget);
    expect(find.byType(NativePart), findsNothing);
  });
}
