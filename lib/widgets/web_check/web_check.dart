import 'package:flutter/foundation.dart';

class WebCheck extends ChangeNotifier {
  static const int maxRounds = 3;

  final Future<bool> Function() _askIfSolved;
  final Future<void> Function() goBack;
  final Uri original;

  Uri _address;
  bool _isAside = false;
  bool _isSolved = false;
  int _round = 1;

  WebCheck({
    required this._address,
    required this.original,
    required this._askIfSolved,
    required this.goBack,
  });

  Uri get address => _address;
  bool get isAside => _isAside;
  bool get isSolved => _isSolved;
  bool get isRepeated => _round > 1;
  bool get isStopped => _round > maxRounds;

  void showAddress(Uri address, {bool isAside = false}) {
    if (address == _address && isAside == _isAside) return;
    _address = address;
    _isAside = isAside;
    notifyListeners();
  }

  void startNextRound() {
    _round++;
    notifyListeners();
  }

  Future<void> look() async {
    if (_isSolved || isStopped || !await _askIfSolved()) return;
    _isSolved = true;
    notifyListeners();
  }
}
