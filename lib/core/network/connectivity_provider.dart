import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Instance unique de [Connectivity], remplaçable dans les tests.
final connectivityProvider = Provider<Connectivity>((ref) => Connectivity());

/// `true` si l'appareil a un réseau (Wi-Fi, données mobiles…), mis à jour
/// en temps réel à chaque changement.
final isOnlineProvider = StreamProvider<bool>((ref) async* {
  final connectivity = ref.watch(connectivityProvider);

  yield _hasNetwork(await connectivity.checkConnectivity());
  yield* connectivity.onConnectivityChanged.map(_hasNetwork);
});

bool _hasNetwork(List<ConnectivityResult> results) =>
    results.any((result) => result != ConnectivityResult.none);