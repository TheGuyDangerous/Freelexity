import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/ambiguity_detection_model.dart';

AmbiguityDetectionResult readDeterminerReply(
  Object? reply,
  String query,
  double threshold,
) {
  try {
    if (reply is! String) throw const FormatException('The reply has no text');
    final data = jsonDecode(reply) as Map<String, dynamic>;
    final isAmbiguous = data['isAmbiguous'] as bool? ?? false;
    final confidence = (data['confidenceScore'] as num?)?.toDouble() ?? 0.0;

    return AmbiguityDetectionResult(
      isAmbiguous: isAmbiguous && confidence >= threshold,
      confidenceScore: confidence,
      ambiguityType: data['ambiguityType'] as String? ?? 'none',
      originalQuery: query,
    );
  } catch (e) {
    debugPrint('Error parsing AI response: $e');
    debugPrint('Response was: $reply');
    return notAmbiguous(query, 'parsing_error');
  }
}

AmbiguityDetectionResult notAmbiguous(String query, String type) =>
    AmbiguityDetectionResult(
      isAmbiguous: false,
      confidenceScore: 0.0,
      ambiguityType: type,
      originalQuery: query,
    );
