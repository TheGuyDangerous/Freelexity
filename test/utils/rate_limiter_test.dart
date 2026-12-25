import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/utils/rate_limiter.dart';

/// A clock that only moves when [sleep] is called or [advance] is used.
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

void main() {
  late FakeTime time;

  setUp(() => time = FakeTime());

  RateLimiter limiter({Duration jitter = Duration.zero, Random? random}) =>
      RateLimiter(
        minInterval: const Duration(seconds: 2),
        maxJitter: jitter,
        clock: time.clock,
        sleep: time.sleep,
        random: random,
      );

  test('the first request goes out straight away', () async {
    await limiter().acquire();
    expect(time.sleeps, isEmpty);
  });

  test('a request right after another waits the full interval', () async {
    final rateLimiter = limiter();
    await rateLimiter.acquire();
    await rateLimiter.acquire();
    expect(time.sleeps, [const Duration(seconds: 2)]);
  });

  test('only the remaining part of the interval is waited', () async {
    final rateLimiter = limiter();
    await rateLimiter.acquire();
    time.advance(const Duration(milliseconds: 500));
    await rateLimiter.acquire();
    expect(time.sleeps, [const Duration(milliseconds: 1500)]);
  });

  test('no wait once the interval has passed', () async {
    final rateLimiter = limiter();
    await rateLimiter.acquire();
    time.advance(const Duration(seconds: 5));
    await rateLimiter.acquire();
    expect(time.sleeps, isEmpty);
  });

  test('jitter adds a random extra delay', () async {
    final rateLimiter = limiter(
      jitter: const Duration(seconds: 1),
      random: FixedRandom(0.5),
    );
    await rateLimiter.acquire();
    await rateLimiter.acquire();
    expect(time.sleeps, [const Duration(milliseconds: 2500)]);
  });

  test('concurrent callers get their own slots', () async {
    final waits = <Duration>[];
    final rateLimiter = RateLimiter(
      minInterval: const Duration(seconds: 2),
      clock: time.clock,
      sleep: (duration) async => waits.add(duration),
    );

    await Future.wait([
      rateLimiter.acquire(),
      rateLimiter.acquire(),
      rateLimiter.acquire(),
    ]);

    expect(waits, [const Duration(seconds: 2), const Duration(seconds: 4)]);
  });
}
