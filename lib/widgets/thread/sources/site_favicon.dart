import 'package:material_ui/material_ui.dart';

import '../../../models/search_result.dart';
import '../../../utils/site_domain.dart';
import '../../common/picture/web_picture.dart';
import 'site_letter.dart';

class SiteFavicon extends StatelessWidget {
  final String site;
  final String? icon;

  const SiteFavicon({super.key, required this.site, this.icon});

  SiteFavicon.ofSource(Map<String, dynamic> source, {super.key})
    : site = siteOf(source),
      icon = source['icon'] as String?;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final domain = domainOf(site);
    Widget favicon = SiteLetter(site: site);
    for (final address in [?icon, if (domain != null) faviconFor(domain)]) {
      favicon = WebPicture(
        address: address,
        placeholder: favicon,
        fit: BoxFit.contain,
        padding: const EdgeInsets.all(3),
      );
    }

    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: ClipOval(child: favicon),
    );
  }
}
