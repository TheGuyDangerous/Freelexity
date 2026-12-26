import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/thread/loading/loading_shimmer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

void main() {
  Future<ColorScheme> pumpShimmer(
    WidgetTester tester, {
    required bool isDarkMode,
  }) async {
    final theme = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: isDarkMode ? Brightness.dark : Brightness.light,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(body: LoadingShimmer(isDarkMode: isDarkMode)),
      ),
    );
    return theme.colorScheme;
  }

  testWidgets('shimmers between the dark surface colors in dark mode', (
    tester,
  ) async {
    final colors = await pumpShimmer(tester, isDarkMode: true);

    final gradient = tester.widget<Shimmer>(find.byType(Shimmer)).gradient;
    expect(gradient.colors.first, colors.surfaceContainerHighest);
    expect(gradient.colors, contains(colors.surfaceContainerHigh));
  });

  testWidgets('shimmers between the light surface colors in light mode', (
    tester,
  ) async {
    final colors = await pumpShimmer(tester, isDarkMode: false);

    final gradient = tester.widget<Shimmer>(find.byType(Shimmer)).gradient;
    expect(gradient.colors.first, colors.surfaceContainer);
    expect(gradient.colors, contains(colors.surface));
  });

  testWidgets('sketches the sources row, the summary and five results', (
    tester,
  ) async {
    await pumpShimmer(tester, isDarkMode: true);

    final column = tester.widget<Column>(
      find
          .descendant(of: find.byType(Shimmer), matching: find.byType(Column))
          .first,
    );
    expect(column.children, hasLength(7));
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });
}
