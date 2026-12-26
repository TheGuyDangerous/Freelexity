import 'dart:math';

class UserAgentRotator {
  UserAgentRotator({List<String>? userAgents, Random? random})
    : _userAgents = List.unmodifiable(userAgents ?? defaultUserAgents),
      _random = random ?? Random() {
    if (_userAgents.isEmpty) {
      throw ArgumentError.value(userAgents, 'userAgents', 'must not be empty');
    }
  }

  static const defaultUserAgents = [
    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/143.0.0.0 Safari/537.36',
    'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/143.0.0.0 Safari/537.36',
    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/143.0.0.0 Safari/537.36 Edg/143.0.0.0',
    'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.6 Safari/605.1.15',
    'Mozilla/5.0 (X11; Linux x86_64; rv:146.0) Gecko/20100101 Firefox/146.0',
  ];

  final List<String> _userAgents;
  final Random _random;
  int? _lastIndex;

  String next() {
    var index = _random.nextInt(_userAgents.length);
    if (index == _lastIndex && _userAgents.length > 1) {
      index = (index + 1) % _userAgents.length;
    }
    _lastIndex = index;
    return _userAgents[index];
  }
}
