import 'package:background_downloader/background_downloader.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationPermission {
  static const String askedKey = 'askedForNotifications';

  const NotificationPermission();

  Future<void> askOnce() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(askedKey) ?? false) return;
    await prefs.setBool(askedKey, true);
    await request();
  }

  Future<void> request() async {
    final permissions = FileDownloader().permissions;
    const notifications = PermissionType.notifications;
    if (await permissions.status(notifications) == PermissionStatus.granted) {
      return;
    }
    await permissions.request(notifications);
  }
}
