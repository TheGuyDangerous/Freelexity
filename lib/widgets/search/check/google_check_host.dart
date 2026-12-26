import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../l10n/l10n.dart';
import '../../../services/search/google/google_search_service.dart';
import '../../../services/search/shared_search_state.dart';
import '../../web_check/web_check.dart';
import '../../web_check/web_check_sheet.dart';
import 'google_check_texts.dart';

class GoogleCheckHost extends StatefulWidget {
  final Widget child;
  final GoogleSearchService? google;

  const GoogleCheckHost({super.key, required this.child, this.google});

  @override
  State<GoogleCheckHost> createState() => _GoogleCheckHostState();
}

class _GoogleCheckHostState extends State<GoogleCheckHost> {
  late final GoogleSearchService _google = widget.google ?? sharedGoogleSearch;

  @override
  void initState() {
    super.initState();
    _google.checks.show = _show;
  }

  Future<void> _show(WebCheck check) {
    return showWebCheckSheet(
      context,
      check: check,
      page: _google.browser.view,
      texts: googleCheckTexts(context.l10n),
      onOpenInBrowser: (address) =>
          launchUrl(address, mode: LaunchMode.externalApplication),
    );
  }

  @override
  void dispose() {
    _google.checks.show = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
