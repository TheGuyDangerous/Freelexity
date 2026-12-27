import 'package:freelexity/services/llm/on_device/downloads/download_device.dart';
import 'package:freelexity/services/llm/on_device/downloads/network_watch.dart';
import 'package:freelexity/services/llm/on_device/downloads/notification_permission.dart';

class FakeNetworkWatch extends NetworkWatch {
  bool offline = false;
  bool mobile = false;

  @override
  bool get isOffline => offline;

  @override
  bool get isMobile => mobile;

  @override
  Future<void> start() async {}

  void change({bool offline = false, bool mobile = false}) {
    this.offline = offline;
    this.mobile = mobile;
    notifyListeners();
  }
}

class FakeDownloadDevice extends DownloadDevice {
  int? freeBytes;
  bool lostDownloads = false;

  @override
  Future<bool> hasRoomFor(int bytes) async =>
      freeBytes == null || freeBytes! >= bytes;

  @override
  Future<bool> hasLostDownloads() async => lostDownloads;
}

class FakeNotificationPermission extends NotificationPermission {
  int requests = 0;

  @override
  Future<void> request() async => requests++;
}
