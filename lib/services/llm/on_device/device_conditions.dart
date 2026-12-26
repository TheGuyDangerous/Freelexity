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
    this.batteryLevel,
    this.charging = false,
  });

  static const DeviceConditions unknown = DeviceConditions();

  final ThermalStatus thermal;
  final bool batterySaver;

  final int? batteryLevel;
  final bool charging;

  bool get tooHot => thermal.index >= ThermalStatus.severe.index;

  bool get shouldSave =>
      thermal.index >= ThermalStatus.moderate.index ||
      batterySaver ||
      (!charging && (batteryLevel ?? 100) <= lowBattery);

  static const int lowBattery = 20;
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
      final level = data['batteryLevel'];
      return DeviceConditions(
        thermal:
            thermal is int &&
                thermal >= 0 &&
                thermal < ThermalStatus.values.length
            ? ThermalStatus.values[thermal]
            : ThermalStatus.none,
        batterySaver: data['batterySaver'] == true,
        batteryLevel: level is int && level >= 0 ? level : null,
        charging: data['charging'] == true,
      );
    } on MissingPluginException {
      return DeviceConditions.unknown;
    } on PlatformException catch (e) {
      debugPrint('Could not read the battery and temperature: $e');
      return DeviceConditions.unknown;
    }
  }
}
