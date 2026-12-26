import 'dart:math';

/// Returns the current time. Injected so tests can control it.
typedef Clock = DateTime Function();

/// Waits for [duration]. Injected so tests do not really wait.
typedef Sleep = Future<void> Function(Duration duration);

Future<void> _realSleep(Duration duration) => Future<void>.delayed(duration);

/// Spaces out requests: each turn starts at least [minInterval] after the
/// previous one, plus a random extra of up to [maxJitter] so the timing is
/// not perfectly regular.
///
/// Callers that arrive at the same time are queued, each getting its own
/// slot, so concurrent searches cannot burst past the limit.
class RateLimiter {
  RateLimiter({
    required this.minInterval,
    this.maxJitter = Duration.zero,
    Clock? clock,
    Random? random,
    Sleep? sleep,
  })  : _clock = clock ?? DateTime.now,
        _random = random ?? Random(),
        _sleep = sleep ?? _realSleep;

  final Duration minInterval;
  final Duration maxJitter;
  final Clock _clock;
  final Random _random;
  final Sleep _sleep;

  DateTime? _nextSlot;

  /// Completes when the caller may send its request.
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
