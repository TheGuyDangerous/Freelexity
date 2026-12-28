import 'dart:async';

import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../common/glass/glass_menu_item.dart';
import '../../common/glass/show_glass_menu.dart';
import 'confirm_removal.dart';
import 'glass_history_row.dart';
import 'swipe_background.dart';

class GlassHistoryItem extends StatelessWidget {
  final Map<String, dynamic> item;
  final bool isLast;
  final VoidCallback onTap;
  final VoidCallback onSearch;
  final VoidCallback onDeleted;

  const GlassHistoryItem({
    super.key,
    required this.item,
    required this.isLast,
    required this.onTap,
    required this.onSearch,
    required this.onDeleted,
  });

  Future<bool> _confirm(BuildContext context) => confirmRemoval(
    context,
    title: context.l10n.libraryDeleteTitle,
    text: item['query'] as String? ?? context.l10n.libraryNoQuery,
    action: context.l10n.dialogDelete,
  );

  Future<void> _delete(BuildContext context) async {
    if (await _confirm(context)) onDeleted();
  }

  Future<void> _openMenu(BuildContext context) async {
    final l10n = context.l10n;
    unawaited(HapticFeedback.mediumImpact());
    final action = await showGlassMenu<VoidCallback>(
      context: context,
      items: [
        GlassMenuItem(
          value: onSearch,
          title: l10n.librarySearchAgain,
          icon: Iconsax.search_normal,
        ),
        GlassMenuItem(
          value: () => _delete(context),
          title: l10n.dialogDelete,
          icon: Iconsax.trash,
          isDestructive: true,
        ),
      ],
    );
    if (context.mounted) action?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: const ValueKey('swipe'),
      direction: DismissDirection.endToStart,
      background: const SwipeBackground(),
      confirmDismiss: (_) => _confirm(context),
      onDismissed: (_) => onDeleted(),
      child: GlassHistoryRow(
        item: item,
        isLast: isLast,
        onTap: onTap,
        onLongPress: () => _openMenu(context),
        onDelete: () => _delete(context),
      ),
    );
  }
}
