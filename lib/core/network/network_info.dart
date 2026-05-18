import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

abstract class NetworkInfo {
  Future<bool> get isConnected;
}

class NetworkInfoImpl implements NetworkInfo {
  final Connectivity _connectivity = Connectivity();

  @override
  Future<bool> get isConnected async {
    // Web/desktop: connectivity_plus often returns an empty list; [].any(...) is false and
    // blocks all API calls (including POST /scan/receipt) even though localhost works.
    if (kIsWeb) return true;
    final result = await _connectivity.checkConnectivity();
    if (result.isEmpty) return true;
    return result.any((r) => r != ConnectivityResult.none);
  }
}
