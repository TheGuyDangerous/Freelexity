import 'package:flutter/services.dart';

import '../device_conditions.dart';

class DownloadDevice {
  final MethodChannel _channel;

  const DownloadDevice([
    this._channel = const MethodChannel(DeviceConditionsReader.channelName),
  ]);

  Future<bool> hasRoomFor(int bytes) async {
    final free = await _ask<int>('freeBytes');
    return free == null || free >= bytes;
  }

  Future<bool> hasLostDownloads() async =>
      await _ask<bool>('hasTransferJobs') == false;

  Future<T?> _ask<T>(String method) async {
    try {
      return await _channel.invokeMethod<T>(method);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}
