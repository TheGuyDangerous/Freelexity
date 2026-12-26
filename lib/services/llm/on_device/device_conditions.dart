import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// How warm the phone is, as Android's PowerManager reports it.
enum ThermalStatus {
  none,
  light,
  moderate,
  severe,
  critical,
  emergency,
  shutdown,
}

/// The phone's temperature and battery, which decide how hard an on-device
/// model may work.
@immutable
class DeviceConditions {
  const DeviceConditions({
    this.thermal = ThermalStatus.none,
    this.batterySaver = false,
    this.batteryLevel,
    this.charging = false,
  });

  /// When nothing is known (iOS, tests, older Android): no limits.
  static const DeviceConditions unknown = DeviceConditions();

  final ThermalStatus thermal;
  final bool batterySaver;

  /// Battery charge in percent, or null when unknown.
  final int? batteryLevel;
  final bool charging;

  /// Running a model now would heat the phone further: Android says it is
  /// throttling the CPU hard already.
  bool get tooHot => thermal.index >= ThermalStatus.severe.index;

  /// The model should write less: the phone is warm, saving battery, or on
  /// a low battery that is not charging.
  bool get shouldSave =>
      thermal.index >= ThermalStatus.moderate.index ||
      batterySaver ||
      (!charging && (batteryLevel ?? 100) <= lowBattery);

  /// At or below this charge (and not charging) answers get shorter.
  static const int lowBattery = 20;
}

/// Reads [DeviceConditions] from the Android side (MainActivity and
/// AssistantActivity answer it). Elsewhere it reports
/// [DeviceConditions.unknown].
class DeviceConditionsReader {
  DeviceConditionsReader({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(channelName);

  /// Must match `DeviceConditionsChannel.NAME` in Kotlin.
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
