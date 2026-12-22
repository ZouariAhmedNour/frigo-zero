import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../domain/food_item.dart';
import '../domain/food_repository.dart';
import 'food_item_mapper.dart';

/// Implémentation Firestore : les aliments sont rangés dans
/// `users/{uid}/items/{itemId}`.
class FirestoreFoodRepository implements FoodRepository {
  FirestoreFoodRepository(this._firestore, this._uid);

  final FirebaseFirestore _firestore;
  final String _uid;

  /// Délai maximal d'attente de la confirmation du serveur.
  static const _ackTimeout = Duration(seconds: 3);

  CollectionReference<Map<String, dynamic>> get _items =>
      _firestore.collection('users').doc(_uid).collection('items');

  @override
  Stream<List<FoodItem>> watchItems() => _items
      .orderBy('expiryDate')
      .snapshots()
      .map((snapshot) => snapshot.docs.map(foodItemFromFirestore).toList())
      .handleError((Object error) => throw mapFirestoreError(error));

  @override
  Stream<FoodItem?> watchItem(String id) => _items
      .doc(id)
      .snapshots()
      .map((doc) => doc.exists ? foodItemFromFirestore(doc) : null)
      .handleError((Object error) => throw mapFirestoreError(error));

  @override
  Future<Result<String>> addItem(FoodItem item) => Result.guard(() async {
    final doc = _items.doc(); // identifiant généré localement
    await _optimistic(
      doc.set({
        ...foodItemToFirestore(item),
        'createdAt': FieldValue.serverTimestamp(),
      }),
    );
    return doc.id;
  }, onError: mapFirestoreError);

  @override
  Future<Result<void>> addItems(List<FoodItem> items) => Result.guard(() {
    final batch = _firestore.batch();
    for (final item in items) {
      batch.set(_items.doc(), {
        ...foodItemToFirestore(item),
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    return _optimistic(batch.commit());
  }, onError: mapFirestoreError);

  @override
  Future<Result<void>> updateItem(FoodItem item) => Result.guard(
    () => _optimistic(
      _items
          .doc(item.id)
          .set(foodItemToFirestore(item), SetOptions(merge: true)),
    ),
    onError: mapFirestoreError,
  );

  @override
  Future<Result<void>> deleteItem(String id) => Result.guard(
    () => _optimistic(_items.doc(id).delete()),
    onError: mapFirestoreError,
  );

  /// Écriture optimiste : Firestore applique la modification localement tout
  /// de suite (la liste se met à jour), puis la synchronise avec le serveur.
  /// Hors ligne, la confirmation n'arrive qu'au retour du réseau : on n'attend
  /// pas plus de [_ackTimeout] pour ne pas bloquer l'interface.
  static Future<void> _optimistic(Future<void> write) =>
      write.timeout(_ackTimeout, onTimeout: () {});
}

/// Traduit une exception Firestore en message compréhensible.
Failure mapFirestoreError(Object error) {
  if (error is Failure) return error;
  if (error is! FirebaseException) return const UnknownFailure();

  return switch (error.code) {
    'permission-denied' => const PermissionFailure(),
    'not-found' => const NotFoundFailure(),
    'unavailable' || 'deadline-exceeded' => const NetworkFailure(),
    _ => const UnknownFailure(),
  };
}
