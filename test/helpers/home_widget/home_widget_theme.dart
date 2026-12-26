import 'package:material_ui/material_ui.dart';

ThemeData theme(Brightness brightness, [Color seed = Colors.blue]) => ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: brightness),
);
