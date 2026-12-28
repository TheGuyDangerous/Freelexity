import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:freelexity/widgets/settings/theme/accent_color_tile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/glass/fake_glass.dart';
import '../../../helpers/l10n/l10n.dart';

void main() {
  testWidgets('the colours of iOS come once each and change the theme', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final glass = FakeGlass();
    final theme = ThemeProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: theme,
        child: localizedApp(
          home: const Scaffold(body: AccentColorTile(color: Colors.blue)),
        ),
      ),
    );

    final look = glass.look('colors');
    final colors = look['colors']! as List<Object?>;
    expect(colors, hasLength(16));
    expect(colors.toSet(), hasLength(16));
    expect(look['selected'], colors.first);

    await glass.change('colors', 1);
    expect(theme.seedColor, Colors.red);
  });
}
