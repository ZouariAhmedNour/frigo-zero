import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Chemins des modèles 3D réellement présents dans l'app.
/// Lu une seule fois depuis le manifeste des assets.
final foodModelPathsProvider = FutureProvider<Set<String>>((ref) async {
  final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
  return manifest
      .listAssets()
      .where((path) => path.startsWith('assets/models/') && path.endsWith('.glb'))
      .toSet();
});