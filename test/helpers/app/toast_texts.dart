import 'package:flutter/services.dart';

List<String> toastTexts(List<MethodCall> calls) => [
  for (final call in calls)
    if (call.method == 'showToast') (call.arguments as Map)['msg'] as String,
];
