import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class LiquidGlass {
  static const MethodChannel channel = MethodChannel('freelexity/glass');

  static bool isAvailable = false;

  static Future<void> load() async {
    if (defaultTargetPlatform != TargetPlatform.iOS) return;
    isAvailable = await channel.invokeMethod<bool>('isAvailable') ?? false;
  }
}
