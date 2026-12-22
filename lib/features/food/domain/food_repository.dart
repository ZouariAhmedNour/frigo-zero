import '../../../core/error/result.dart';
import 'food_item.dart';

/// Contrat d'accès aux aliments de l'utilisateur connecté.
abstract interface class FoodRepository {
  /// Liste des aliments, triée par date de péremption, en temps réel.
  Stream<List<FoodItem>> watchItems();

  /// Un aliment en temps réel (`null` s'il a été supprimé).
  Stream<FoodItem?> watchItem(String id);

  /// Ajoute un aliment et renvoie son identifiant.
  Future<Result<String>> addItem(FoodItem item);

  /// Modifie un aliment (ou le recrée s'il vient d'être supprimé :
  /// c'est ce qui permet d'annuler une suppression).
  Future<Result<void>> updateItem(FoodItem item);

  Future<Result<void>> deleteItem(String id);

    /// Ajoute plusieurs aliments d'un coup (tout ou rien).
  Future<Result<void>> addItems(List<FoodItem> items);
}