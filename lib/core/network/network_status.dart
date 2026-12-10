import 'package:connectivity_plus/connectivity_plus.dart';

abstract interface class NetworkStatus {
  Future<bool> isConnected();
}

/// This is a local mock, so we check whether a network interface is available,
/// not an external server. Wi-Fi without upstream internet may still be online.
class DeviceNetworkStatus implements NetworkStatus {
  DeviceNetworkStatus({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Future<bool> isConnected() async {
    final results = await _connectivity.checkConnectivity();
    return results.any((result) => result != ConnectivityResult.none);
  }
}
