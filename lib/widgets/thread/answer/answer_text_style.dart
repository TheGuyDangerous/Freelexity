import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';

MarkdownStyleSheet answerTextStyle(BuildContext context) {
  final theme = Theme.of(context);
  final colors = theme.colorScheme;
  final texts = theme.textTheme;
  final body = texts.bodyLarge!.copyWith(height: 1.5);
  final small = texts.bodyMedium;
  final box = BoxDecoration(
    color: colors.surfaceContainerLow,
    borderRadius: BorderRadius.circular(8),
  );
  TextStyle? heading(TextStyle? style) =>
      style?.copyWith(fontWeight: FontWeight.bold);

  return MarkdownStyleSheet(
    p: body,
    a: TextStyle(color: colors.primary),
    strong: const TextStyle(fontWeight: FontWeight.bold),
    em: const TextStyle(fontStyle: FontStyle.italic),
    del: const TextStyle(decoration: TextDecoration.lineThrough),
    h1: heading(texts.titleLarge),
    h2: heading(texts.titleLarge?.copyWith(fontSize: 20)),
    h3: heading(texts.titleMedium?.copyWith(fontSize: 18)),
    h4: heading(texts.titleMedium),
    h5: heading(texts.titleMedium),
    h6: heading(texts.titleMedium),
    h1Padding: const EdgeInsets.only(top: 8),
    h2Padding: const EdgeInsets.only(top: 8),
    h3Padding: const EdgeInsets.only(top: 8),
    blockSpacing: 12,
    listIndent: MediaQuery.textScalerOf(context).scale(28),
    listBullet: body.copyWith(color: colors.primary),
    checkbox: body,
    code: small?.copyWith(fontFamily: 'monospace', fontSize: 13.5),
    codeblockPadding: const EdgeInsets.all(12),
    codeblockDecoration: box,
    blockquote: body.copyWith(color: colors.onSurfaceVariant),
    blockquotePadding: const EdgeInsets.symmetric(horizontal: 12),
    blockquoteDecoration: BoxDecoration(
      border: BorderDirectional(
        start: BorderSide(color: colors.primary, width: 3),
      ),
    ),
    tableHead: small?.copyWith(fontWeight: FontWeight.bold),
    tableBody: small,
    tableBorder: TableBorder.all(color: colors.outlineVariant),
    tableHeadAlign: TextAlign.start,
    tableCellsPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    horizontalRuleDecoration: BoxDecoration(
      border: Border(top: BorderSide(color: colors.outlineVariant)),
    ),
  );
}
