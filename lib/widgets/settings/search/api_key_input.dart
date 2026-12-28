import 'package:material_ui/material_ui.dart';

import '../common/field_card.dart';

class ApiKeyInput extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData icon;
  final VoidCallback onChanged;
  final bool isHidden;

  const ApiKeyInput({
    super.key,
    required this.label,
    required this.controller,
    required this.icon,
    required this.onChanged,
    this.isHidden = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FieldCard(
      child: ListTile(
        leading: Icon(icon, color: theme.colorScheme.onSurfaceVariant),
        title: TextField(
          controller: controller,
          obscureText: isHidden,
          autocorrect: false,
          enableSuggestions: false,
          smartDashesType: SmartDashesType.disabled,
          smartQuotesType: SmartQuotesType.disabled,
          style: TextStyle(color: theme.colorScheme.onSurface),
          decoration: InputDecoration(
            labelText: label,
            labelStyle: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            border: InputBorder.none,
          ),
          onChanged: (_) => onChanged(),
        ),
      ),
    );
  }
}
