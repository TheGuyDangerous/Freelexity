import 'package:flutter/services.dart';

import '../app/plugin_mocks.dart';

class FakeAlert {
  final List<MethodCall> _calls;

  FakeAlert({required int answer})
    : _calls = mockChannel(
        'freelexity/glass',
        (call) => call.method == 'alert' ? answer : null,
      );

  Map<Object?, Object?> get look =>
      _calls.single.arguments as Map<Object?, Object?>;

  List<Object?> get titles => [
    for (final action in look['actions']! as List<Object?>)
      (action! as Map<Object?, Object?>)['title'],
  ];
}
