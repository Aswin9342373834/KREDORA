import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

class ConnectivityService {
  ConnectivityService._();
  static final ConnectivityService instance = ConnectivityService._();

  final Connectivity _connectivity = Connectivity();
  final ValueNotifier<bool> isOnlineNotifier = ValueNotifier<bool>(true);
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  Future<void> init() async {
    try {
      final results = await _connectivity.checkConnectivity();
      _updateConnectionStatus(results);
      _subscription = _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
    } catch (_) {
      isOnlineNotifier.value = true;
    }
  }

  void _updateConnectionStatus(List<ConnectivityResult> results) {
    final hasConnection = results.any((r) => r != ConnectivityResult.none);
    isOnlineNotifier.value = hasConnection;
  }

  bool get isOnline => isOnlineNotifier.value;

  void dispose() {
    _subscription?.cancel();
  }
}
