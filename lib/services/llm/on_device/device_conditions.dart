import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum ThermalStatus {
  none,
  light,
  moderate,
  severe,
  critical,
  emergency,
  shutdown,
}

@immutable
class DeviceConditions {
  const DeviceConditions({
    this.thermal = ThermalStatus.none,
    this.batterySaver = false,
  });

  static const DeviceConditions unknown = DeviceConditions();

  final ThermalStatus thermal;
  final bool batterySaver;

  bool get tooHot => thermal.index >= ThermalStatus.severe.index;

  bool get shouldSave =>
      batterySaver || thermal.index >= ThermalStatus.moderate.index;
}

class DeviceConditionsReader {
  DeviceConditionsReader({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(channelName);

  static const String channelName = 'com.sannidhya.freelexity/device';

  final MethodChannel _channel;

  Future<DeviceConditions> read() async {
    try {
      final data = await _channel.invokeMapMethod<String, Object?>(
        'conditions',
      );
      if (data == null) return DeviceConditions.unknown;
      final thermal = data['thermal'];
      return DeviceConditions(
        thermal:
            thermal is int &&
                thermal >= 0 &&
                thermal < ThermalStatus.values.length
            ? ThermalStatus.values[thermal]
            : ThermalStatus.none,
        batterySaver: data['batterySaver'] == true,
      );
    } on MissingPluginException {
      return DeviceConditions.unknown;
    } on PlatformException catch (e) {
      debugPrint('Could not read the battery and temperature: $e');
      return DeviceConditions.unknown;
    }
  }
}
