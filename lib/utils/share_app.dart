import 'package:flutter/widgets.dart';

import '../l10n/l10n.dart';
import 'constants.dart';
import 'share_helper.dart';

void shareApp(BuildContext context, Rect button) {
  final l10n = context.l10n;
  shareText(
    l10n.shareAppText(AppConstants.appName, AppConstants.githubUrl),
    origin: button,
    copiedMessage: l10n.shareLinkCopied,
  );
}
