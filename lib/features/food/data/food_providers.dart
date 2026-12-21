import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/auth_providers.dart';
import '../domain/food_item.dart';
import '../domain/food_repository.dart';
import 'firestore_food_repository.dart';

final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

/// Repository lié à l'utilisateur connecté. Se recrée automatiquement
/// si l'utilisateur change (déconnexion puis connexion avec un autre compte).
final foodRepositoryProvider = Provider<FoodRepository>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) throw StateError('Aucun utilisateur connecté.');
  return FirestoreFoodRepository(ref.watch(firestoreProvider), uid);
});

/// Tous les aliments, en temps réel.
final foodItemsProvider = StreamProvider.autoDispose<List<FoodItem>>(
  (ref) => ref.watch(foodRepositoryProvider).watchItems(),
);

/// Un aliment précis, en temps réel (écran de détail ou de modification).
final foodItemProvider = StreamProvider.autoDispose.family<FoodItem?, String>(
  (ref, id) => ref.watch(foodRepositoryProvider).watchItem(id),
);