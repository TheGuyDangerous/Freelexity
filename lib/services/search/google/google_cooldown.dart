import '../../../models/search_result.dart';
import '../../../utils/rate_limiter.dart';
import '../search_exceptions.dart';

class GoogleCooldown {
  static const Duration _afterBlock = Duration(minutes: 5);
  static const Duration _afterInterstitial = Duration(minutes: 1);

  final Clock _clock;

  DateTime? _blockedUntil;
  SearchBlockReason? _reason;

  GoogleCooldown(this._clock);

  SearchBlockedException start(SearchBlockReason reason) {
    final pause = switch (reason) {
      SearchBlockReason.captcha ||
      SearchBlockReason.unusualTraffic => _afterBlock,
      SearchBlockReason.consent ||
      SearchBlockReason.unsupportedClient => _afterInterstitial,
    };
    _reason = reason;
    _blockedUntil = _clock().add(pause);
    return SearchBlockedException(SearchProviderType.google, reason);
  }

  void throwIfActive() {
    final until = _blockedUntil;
    final reason = _reason;
    if (until == null || reason == null) return;
    if (_clock().isBefore(until)) {
      throw SearchBlockedException(SearchProviderType.google, reason);
    }
    _blockedUntil = null;
    _reason = null;
  }
}
