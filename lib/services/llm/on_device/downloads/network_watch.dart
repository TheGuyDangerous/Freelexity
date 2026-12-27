import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

class NetworkWatch extends ChangeNotifier {
  StreamSubscription<List<ConnectivityResult>>? _changes;
  List<ConnectivityResult> _networks = const [];

  bool get isOffline => _networks.contains(ConnectivityResult.none);

  bool get isMobile =>
      _networks.contains(ConnectivityResult.mobile) &&
      !_networks.contains(ConnectivityResult.wifi) &&
      !_networks.contains(ConnectivityResult.ethernet);

  Future<void> start() async {
    final connectivity = Connectivity();
    _changes ??= connectivity.onConnectivityChanged.listen(_update);
    _update(await connectivity.checkConnectivity());
  }

  void _update(List<ConnectivityResult> networks) {
    _networks = networks;
    notifyListeners();
  }

  @override
  void dispose() {
    _changes?.cancel();
    super.dispose();
  }
}
