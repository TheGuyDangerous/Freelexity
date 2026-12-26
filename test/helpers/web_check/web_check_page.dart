import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/widgets/search/check/google_check_texts.dart';
import 'package:freelexity/widgets/web_check/web_check.dart';
import 'package:freelexity/widgets/web_check/web_check_sheet.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';

class WebCheckTester {
  final WidgetTester tester;
  final List<Uri> openedInBrowser = [];
  bool isSolved = false;
  bool isClosed = false;
  int timesBack = 0;

  late final WebCheck check = WebCheck(
    address: Uri.parse('https://www.google.com/sorry/index?continue=x'),
    original: Uri.parse('https://www.google.com/search?q=jaguar'),
    askIfSolved: () async => isSolved,
    goBack: () async => timesBack++,
  );

  WebCheckTester(this.tester);

  Future<void> open({Locale locale = L10n.fallbackLocale}) async {
    await tester.pumpWidget(
      localizedApp(
        locale: locale,
        home: const Scaffold(body: Text('Searching')),
      ),
    );
    final context = tester.element(find.text('Searching'));
    showWebCheckSheet(
      context,
      check: check,
      page: const Placeholder(),
      texts: googleCheckTexts(context.l10n),
      onOpenInBrowser: openedInBrowser.add,
    ).whenComplete(() => isClosed = true).ignore();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> wait() => tester.pump(const Duration(milliseconds: 400));

  Future<void> close() async {
    if (!isClosed) Navigator.of(tester.element(find.byType(Placeholder))).pop();
    await tester.pumpAndSettle();
  }
}
