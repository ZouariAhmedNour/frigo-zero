import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/auth_providers.dart';
import '../domain/food_category.dart';
import '../domain/shelf_life.dart';
import '../domain/shelf_life_repository.dart';
import 'firestore_shelf_life_repository.dart';
import 'food_providers.dart';

final shelfLifeRepositoryProvider = Provider<ShelfLifeRepository>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) throw StateError('Aucun utilisateur connecté.');
  return FirestoreShelfLifeRepository(ref.watch(firestoreProvider), uid);
});

/// Durées apprises, en temps réel. Gardées en mémoire tant que
/// l'utilisateur est connecté (recréées s'il change de compte).
final learnedShelfLifeProvider =
    StreamProvider<Map<FoodCategory, LearnedShelfLife>>((ref) {
  if (ref.watch(currentUserIdProvider) == null) return Stream.value(const {});
  return ref.watch(shelfLifeRepositoryProvider).watchLearned();
});

/// Estimateur prêt à l'emploi (durées par défaut tant que rien n'est chargé).
final shelfLifeEstimatorProvider = Provider<ShelfLifeEstimator>(
  (ref) => ShelfLifeEstimator(ref.watch(learnedShelfLifeProvider).value ?? const {}),
);