import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/models/search_result.dart';
import 'package:freelexity/widgets/settings/search/search_provider_settings.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';

Future<List<SearchProviderType>> pumpProviderSettings(
  WidgetTester tester, {
  SearchProviderType initial = SearchProviderType.brave,
  bool hasBraveApiKey = false,
  Locale locale = L10n.fallbackLocale,
}) async {
  final changes = <SearchProviderType>[];
  var provider = initial;
  await tester.pumpWidget(
    localizedApp(
      locale: locale,
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => SearchProviderSettings(
            provider: provider,
            hasBraveApiKey: hasBraveApiKey,
            onChanged: (value) {
              changes.add(value);
              setState(() => provider = value);
            },
          ),
        ),
      ),
    ),
  );
  return changes;
}
