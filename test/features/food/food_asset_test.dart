import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/features/food/domain/food_category.dart';
import 'package:frigo_zero/features/food/presentation/food_asset.dart';

void main() {
  test('reconnaît un aliment à son nom, avec accents et pluriels', () {
    expect(FoodAsset.fromName('Yaourt nature'), FoodAsset.custard);
    expect(FoodAsset.fromName('Œufs bio x12'), FoodAsset.egg);
    expect(FoodAsset.fromName('Tomates cerises'), FoodAsset.tomato);
    expect(FoodAsset.fromName('Escalope de dinde'), FoodAsset.poultry);
  });

  test('les mots-clés précis passent avant les plus généraux', () {
    expect(FoodAsset.fromName('Jus de pomme'), FoodAsset.juice);
    expect(FoodAsset.fromName('Pommes de terre'), FoodAsset.potato);
    expect(FoodAsset.fromName('Pommes Golden'), FoodAsset.apple);
  });

  test('« lait » ne reconnaît pas « laitue »', () {
    expect(FoodAsset.fromName('Lait demi-écrémé'), FoodAsset.milk);
    expect(FoodAsset.fromName('Laitue'), FoodAsset.leafyGreen);
  });

  test('nom inconnu : illustration de la catégorie', () {
    expect(FoodAsset.fromName('Truc mystère'), isNull);
    expect(FoodAsset.forCategory(FoodCategory.meat), FoodAsset.meat);
  });

   test('chaque illustration a un chemin de modèle 3D associé', () {
    expect(FoodAsset.apple.modelPath, 'assets/models/apple.glb');
    expect(FoodAsset.leafyGreen.modelPath, 'assets/models/leafy_green.glb');
  });
}