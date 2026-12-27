import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class LiquidGlass {
  static const MethodChannel _channel = MethodChannel('freelexity/glass');

  static bool isAvailable = false;

  static Future<void> load() async {
    if (defaultTargetPlatform != TargetPlatform.iOS) return;
    isAvailable = await _channel.invokeMethod<bool>('isAvailable') ?? false;
  }
}
