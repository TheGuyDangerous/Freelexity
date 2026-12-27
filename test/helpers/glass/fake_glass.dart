import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/utils/liquid_glass.dart';

import '../app/plugin_mocks.dart';

class FakeGlass {
  final List<MethodCall> _calls = mockChannel(
    'flutter/platform_views',
    (call) => call.method == 'create' ? _letItShow(call.arguments) : null,
  );

  FakeGlass() {
    LiquidGlass.isAvailable = true;
    addTearDown(() => LiquidGlass.isAvailable = false);
  }

  static Object? _letItShow(Object? part) {
    final id = (part! as Map<Object?, Object?>)['id'];
    mockChannel('freelexity/glass/$id', (_) => null);
    return null;
  }

  int count(String method) =>
      _calls.where((call) => call.method == method).length;

  Map<Object?, Object?> look(String type, [int index = 0]) {
    final params = _part(type, index)['params']! as Uint8List;
    return const StandardMessageCodec().decodeMessage(
      ByteData.sublistView(params),
    ) as Map<Object?, Object?>;
  }

  List<MethodCall> listen(String type) =>
      mockChannel(_channel(type, 0), (_) => null);

  Future<void> change(String type, Object? value, [int index = 0]) =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
            _channel(type, index),
            const StandardMethodCodec().encodeMethodCall(
              MethodCall('changed', value),
            ),
            (_) {},
          );

  String _channel(String type, int index) =>
      'freelexity/glass/${_part(type, index)['id']}';

  Map<Object?, Object?> _part(String type, int index) => _calls
      .where((call) => call.method == 'create')
      .map((call) => call.arguments as Map<Object?, Object?>)
      .where((part) => part['viewType'] == 'freelexity/glass_$type')
      .elementAt(index);
}
