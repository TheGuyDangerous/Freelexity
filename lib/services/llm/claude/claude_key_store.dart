import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ClaudeKeyStore {
  static const String _name = 'claudeApiKey';
  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.unlocked_this_device,
    ),
  );

  const ClaudeKeyStore();

  Future<String> read() async {
    try {
      return await _storage.read(key: _name) ?? '';
    } on PlatformException catch (e) {
      debugPrint('Could not read the Claude key: ${e.code}');
      return '';
    } on MissingPluginException {
      return '';
    }
  }

  Future<void> save(String key) => _storage.write(key: _name, value: key);

  Future<void> remove() => _storage.delete(key: _name);
}
