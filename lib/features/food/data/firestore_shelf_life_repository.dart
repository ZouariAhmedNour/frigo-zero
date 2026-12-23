import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/error/result.dart';
import '../domain/food_category.dart';
import '../domain/shelf_life.dart';
import '../domain/shelf_life_repository.dart';
import 'firestore_food_repository.dart';

/// Durées apprises rangées dans `users/{uid}/shelfLife/{catégorie}`.
class FirestoreShelfLifeRepository implements ShelfLifeRepository {
  FirestoreShelfLifeRepository(this._firestore, this._uid);

  final FirebaseFirestore _firestore;
  final String _uid;

  static const _ackTimeout = Duration(seconds: 3);

  CollectionReference<Map<String, dynamic>> get _docs =>
      _firestore.collection('users').doc(_uid).collection('shelfLife');

 @override
  Stream<Map<FoodCategory, LearnedShelfLife>> watchLearned() => _docs
      .snapshots()
      .map(
        (snapshot) => Map.fromEntries([
          for (final doc in snapshot.docs) ?_entryOf(doc),
        ]),
      )
      .handleError((Object error) => throw mapFirestoreError(error));

  /// Convertit un document en entrée de la map (`null` si la catégorie
  /// est inconnue : le document est alors ignoré).
  static MapEntry<FoodCategory, LearnedShelfLife>? _entryOf(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final category = FoodCategory.values.asNameMap()[doc.id];
    if (category == null) return null;

    final data = doc.data();
    return MapEntry(
      category,
      LearnedShelfLife(
        days: (data['days'] as num?)?.toInt() ?? category.defaultShelfLifeDays,
        samples: (data['samples'] as num?)?.toInt() ?? 1,
      ),
    );
  }

  @override
  Future<Result<void>> save(FoodCategory category, LearnedShelfLife value) =>
      Result.guard(
        () => _docs.doc(category.name).set({
          'days': value.days,
          'samples': value.samples,
          'updatedAt': FieldValue.serverTimestamp(),
        }).timeout(_ackTimeout, onTimeout: () {}),
        onError: mapFirestoreError,
      );

  @override
  Future<Result<void>> reset() => Result.guard(() async {
        final snapshot = await _docs.get();
        final batch = _firestore.batch();
        for (final doc in snapshot.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit().timeout(_ackTimeout, onTimeout: () {});
      }, onError: mapFirestoreError);
}