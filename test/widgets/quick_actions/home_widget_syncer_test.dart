import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/services/quick_actions/home_widget_look.dart';
import 'package:freelexity/services/quick_actions/home_widget_sync.dart';
import 'package:freelexity/widgets/quick_actions/home_widget_syncer.dart';
import 'package:material_ui/material_ui.dart';

class _RecordingSync extends HomeWidgetSync {
  final List<HomeWidgetLook> applied = [];

  @override
  Future<void> apply(HomeWidgetLook look) async {
    if (applied.isEmpty || applied.last != look) applied.add(look);
  }
}

void main() {
  late _RecordingSync sync;

  setUp(() => sync = _RecordingSync());

  Widget app({
    required Brightness brightness,
    Locale locale = const Locale('en'),
    bool? enabled = true,
  }) => MaterialApp(
    locale: locale,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: brightness,
      ),
    ),
    localizationsDelegates: L10n.delegates,
    supportedLocales: L10n.supportedLocales,
    builder: (context, child) =>
        HomeWidgetSyncer(sync: sync, enabled: enabled, child: child!),
    home: const Text('home'),
  );

  testWidgets('hands the theme and the language to the widgets', (
    tester,
  ) async {
    await tester.pumpWidget(app(brightness: Brightness.dark));
    await tester.pumpAndSettle();

    expect(sync.applied, hasLength(1));
    expect(sync.applied.single.dark, isTrue);
    expect(sync.applied.single.searchHint, 'Ask anything...');
  });

  testWidgets('again when the theme or the language changes', (tester) async {
    await tester.pumpWidget(app(brightness: Brightness.dark));
    await tester.pumpAndSettle();

    await tester.pumpWidget(app(brightness: Brightness.light));
    await tester.pumpAndSettle();
    expect(sync.applied.last.dark, isFalse);

    await tester.pumpWidget(
      app(brightness: Brightness.light, locale: const Locale('fr')),
    );
    await tester.pumpAndSettle();
    expect(sync.applied.last.searchHint, 'Posez votre question...');
  });

  testWidgets('leaves platforms without widgets alone', (tester) async {
    await tester.pumpWidget(app(brightness: Brightness.dark, enabled: null));
    await tester.pumpAndSettle();

    expect(sync.applied, isEmpty);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
