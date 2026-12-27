import 'dart:math';

import '../../../utils/rate_limiter.dart';

RateLimiter googleRateLimiter(Clock clock, Random? random, Sleep sleep) =>
    RateLimiter(
      minInterval: const Duration(seconds: 2),
      maxJitter: const Duration(milliseconds: 1500),
      clock: clock,
      random: random,
      sleep: sleep,
    );
