import 'package:connectivity_plus/connectivity_plus.dart';

/// Abstraction over connectivity_plus so SyncService can be unit-tested
/// with a fake instead of a real platform channel — see
/// test/sync/sync_service_test.dart.
abstract class ConnectivityChecker {
  Future<bool> get isOffline;
}

class RealConnectivityChecker implements ConnectivityChecker {
  const RealConnectivityChecker();

  @override
  Future<bool> get isOffline async {
    final result = await Connectivity().checkConnectivity();
    return result.length == 1 && result.contains(ConnectivityResult.none);
  }
}
