import '../../../core/error/result.dart';
import 'food_category.dart';
import 'shelf_life.dart';

/// Contrat de stockage des durées apprises de l'utilisateur.
abstract interface class ShelfLifeRepository {
  Stream<Map<FoodCategory, LearnedShelfLife>> watchLearned();

  Future<Result<void>> save(FoodCategory category, LearnedShelfLife value);

  /// Oublie tout ce qui a été appris.
  Future<Result<void>> reset();
}