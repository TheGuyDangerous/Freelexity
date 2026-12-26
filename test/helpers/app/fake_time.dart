import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

class FakeTime {
  DateTime now = DateTime.utc(2026, 1, 1, 12);
  final List<Duration> sleeps = [];

  DateTime clock() => now;

  Future<void> sleep(Duration duration) async {
    sleeps.add(duration);
    now = now.add(duration);
  }

  void advance(Duration duration) => now = now.add(duration);
}

class FixedRandom implements Random {
  FixedRandom(this.value);

  final double value;

  @override
  double nextDouble() => value;

  @override
  int nextInt(int max) => (value * max).floor();

  @override
  bool nextBool() => value >= 0.5;
}
