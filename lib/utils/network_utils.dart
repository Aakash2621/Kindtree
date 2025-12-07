import 'package:connectivity_plus/connectivity_plus.dart';

class NetworkUtils {
  static final Connectivity _connectivity = Connectivity();

  /// Check if device has internet connection
  static Future<bool> hasInternetConnection() async {
    try {
      final connectivityResult = await _connectivity.checkConnectivity();
      
      // Check if connected to any network
      if (connectivityResult.isEmpty || 
          connectivityResult.contains(ConnectivityResult.none)) {
        return false;
      }
      
      // For mobile, wifi, ethernet - assume internet is available
      // Note: This doesn't guarantee actual internet, just network connection
      return connectivityResult.isNotEmpty && 
          !connectivityResult.contains(ConnectivityResult.none);
    } catch (e) {
      return false;
    }
  }

  /// Get current connectivity status
  static Future<List<ConnectivityResult>> getConnectivityStatus() async {
    try {
      return await _connectivity.checkConnectivity();
    } catch (e) {
      return [ConnectivityResult.none];
    }
  }

  /// Stream of connectivity changes
  static Stream<List<ConnectivityResult>> get connectivityStream {
    return _connectivity.onConnectivityChanged;
  }

  /// Check if connected to WiFi
  static Future<bool> isConnectedToWifi() async {
    final results = await getConnectivityStatus();
    return results.contains(ConnectivityResult.wifi);
  }

  /// Check if connected to mobile data
  static Future<bool> isConnectedToMobile() async {
    final results = await getConnectivityStatus();
    return results.contains(ConnectivityResult.mobile);
  }
}

