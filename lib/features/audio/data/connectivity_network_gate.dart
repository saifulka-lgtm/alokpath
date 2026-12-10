import 'package:connectivity_plus/connectivity_plus.dart';

import 'package:alokpath/features/audio/domain/network_gate.dart';

/// connectivity_plus দিয়ে দেখে ফোন ওয়াইফাই বা তারের নেটে আছে কি না।
class ConnectivityNetworkGate implements NetworkGate {
  const ConnectivityNetworkGate();

  @override
  Future<bool> isUnmetered() async {
    final List<ConnectivityResult> r = await Connectivity().checkConnectivity();
    return r.contains(ConnectivityResult.wifi) ||
        r.contains(ConnectivityResult.ethernet);
  }
}
