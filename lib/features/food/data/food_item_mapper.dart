import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/food_category.dart';
import '../domain/food_item.dart';

/// Convertit un document Firestore en [FoodItem].
/// Tolérant : un champ manquant ou invalide reçoit une valeur par défaut.
FoodItem foodItemFromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
  final data = doc.data() ?? const <String, dynamic>{};
  final now = DateTime.now();

  return FoodItem(
    id: doc.id,
    name: data['name'] as String? ?? '',
    category: FoodCategory.fromName(data['category'] as String?),
    quantity: (data['quantity'] as num?)?.toInt() ?? 1,
    purchaseDate: _toDate(data['purchaseDate']) ?? now,
    expiryDate: _toDate(data['expiryDate']) ?? now,
    expirySource:
        ExpirySource.values.asNameMap()[data['expirySource']] ??
            ExpirySource.manual,
    openedAt: _toDate(data['openedAt']),
  );
}

/// Convertit un [FoodItem] en données Firestore.
/// L'identifiant n'est pas stocké dans les données : c'est le nom du document.
Map<String, dynamic> foodItemToFirestore(FoodItem item) => {
      'name': item.name.trim(),
      'category': item.category.name,
      'quantity': item.quantity,
      'purchaseDate': Timestamp.fromDate(item.purchaseDate),
      'expiryDate': Timestamp.fromDate(item.expiryDate),
      'expirySource': item.expirySource.name,
      'openedAt':
          item.openedAt == null ? null : Timestamp.fromDate(item.openedAt!),
      'updatedAt': FieldValue.serverTimestamp(),
    };

DateTime? _toDate(Object? value) => value is Timestamp ? value.toDate() : null;