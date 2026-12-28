import 'dart:math';

import 'package:flutter/widgets.dart';

const double _iconsAndEdges = 198;
const double _widestBar = 284;
const double _largestText = 1.25;

double glassTabsWidth(BuildContext context, Iterable<String> titles) {
  final textScaler = MediaQuery.textScalerOf(context)
      .clamp(maxScaleFactor: _largestText);
  var widest = 0.0;
  for (final title in titles) {
    final width = TextPainter.computeWidth(
      text: TextSpan(
        text: title,
        style: const TextStyle(
          fontFamily: 'CupertinoSystemText',
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: Directionality.of(context),
      textScaler: textScaler,
    );
    widest = max(widest, width);
  }
  return min(_iconsAndEdges + widest, _widestBar);
}
