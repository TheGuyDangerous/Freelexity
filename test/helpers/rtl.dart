import 'package:freelexity/theme/theme_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

Widget rtl(Widget child) => ChangeNotifierProvider(
  create: (_) => ThemeProvider(),
  child: MaterialApp(
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(body: child),
    ),
  ),
);
