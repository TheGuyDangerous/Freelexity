import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/common/glass/glass_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/glass/fake_glass.dart';
import '../../../helpers/llm/fake_claude.dart';
import '../../../helpers/settings/claude_key_page.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('checks a typed key with a glass button', (tester) async {
    forgetClaudeKey();
    final glass = FakeGlass();
    final claude = FakeClaude();
    await pumpClaudeKeyCard(tester, claude);

    expect(glass.look('button')['text'], 'Check key');
    expect(glass.look('button')['isEnabled'], isFalse);
    expect(tester.widget<TextField>(find.byType(TextField)).obscureText, true);

    await tester.enterText(find.byType(TextField), testClaudeKey);
    await tester.pump();
    await glass.change('button', null);
    await tester.pumpAndSettle();

    expect(claude.requests, hasLength(1));
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('removes a saved key with a red glass button', (tester) async {
    saveClaudeKey();
    final glass = FakeGlass();
    await pumpClaudeKeyCard(tester, FakeClaude());

    final remove = tester.widget<GlassButton>(find.byType(GlassButton).last);
    expect(remove.text, 'Remove');
    expect(remove.isDestructive, isTrue);
    await glass.change('button', null, 1);
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
  });
}
