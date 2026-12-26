import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';

String ambiguityTypeName(AppLocalizations l10n, String type) {
  return switch (type) {
    'named_entity' => l10n.ambiguityTypeNamedEntity,
    'terminology' => l10n.ambiguityTypeTerminology,
    'acronym' => l10n.ambiguityTypeAcronym,
    'homonym' => l10n.ambiguityTypeHomonym,
    'missing_context' => l10n.ambiguityTypeMissingContext,
    _ => l10n.ambiguityTypeOther,
  };
}

IconData ambiguityTypeIcon(String type) {
  return switch (type) {
    'named_entity' => Icons.person_outline,
    'terminology' => Icons.text_fields,
    'acronym' => Icons.short_text,
    'homonym' => Icons.double_arrow,
    'missing_context' => Icons.visibility_off,
    _ => Icons.help_outline,
  };
}
