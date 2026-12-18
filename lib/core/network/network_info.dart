/// Contract for checking device network connectivity.
abstract interface class NetworkInfo {
  Future<bool> get isConnected;
}
