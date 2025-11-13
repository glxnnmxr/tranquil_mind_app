import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

class ConnectivityService extends ChangeNotifier {
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _hasInternet = true;

  bool get hasInternet => _hasInternet;

  ConnectivityService() {
    _init();
  }

  Future<void> _init() async {
    await checkConnectivity();

    _subscription = _connectivity.onConnectivityChanged.listen(
      _updateConnectivityStatus,
    );
  }

  Future<void> checkConnectivity() async {
    final results = await _connectivity.checkConnectivity();
    _updateConnectivityStatus(results);
  }

  void _updateConnectivityStatus(List<ConnectivityResult> results) {
    final hasInternet = results.any((r) => r != ConnectivityResult.none);
    if (_hasInternet != hasInternet) {
      _hasInternet = hasInternet;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
