import 'dart:math';

typedef Clock = DateTime Function();

typedef Sleep = Future<void> Function(Duration duration);

class RateLimiter {
  RateLimiter({
    required this.minInterval,
    this.maxJitter = Duration.zero,
    Clock? clock,
    Random? random,
    Sleep? sleep,
  }) : _clock = clock ?? DateTime.now,
       _random = random ?? Random(),
       _sleep = sleep ?? Future<void>.delayed;

  final Duration minInterval;
  final Duration maxJitter;
  final Clock _clock;
  final Random _random;
  final Sleep _sleep;

  DateTime? _nextSlot;

  Future<void> wait() async {
    final wait = _nextSlot?.difference(_clock()) ?? Duration.zero;
    if (wait > Duration.zero) await _sleep(wait);
  }

  Future<void> acquire() async {
    final now = _clock();
    final nextSlot = _nextSlot;
    final slot = nextSlot == null || nextSlot.isBefore(now) ? now : nextSlot;
    _nextSlot = slot.add(minInterval + _jitter());

    final wait = slot.difference(now);
    if (wait > Duration.zero) {
      await _sleep(wait);
    }
  }

  Duration _jitter() {
    if (maxJitter <= Duration.zero) return Duration.zero;
    return Duration(
      microseconds: (_random.nextDouble() * maxJitter.inMicroseconds).round(),
    );
  }
}
