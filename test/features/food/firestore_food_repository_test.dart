import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/core/error/result.dart';
import 'package:frigo_zero/features/food/data/firestore_food_repository.dart';
import 'package:frigo_zero/features/food/domain/food_category.dart';
import 'package:frigo_zero/features/food/domain/food_item.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late FirestoreFoodRepository repository;

  final yogurt = FoodItem(
    name: 'Yaourt nature',
    category: FoodCategory.dairy,
    purchaseDate: DateTime(2026, 12, 19),
    expiryDate: DateTime(2026, 12, 31),
    expirySource: ExpirySource.scanned,
  );
  final chicken = FoodItem(
    name: 'Poulet',
    category: FoodCategory.meat,
    purchaseDate: DateTime(2026, 12, 19),
    expiryDate: DateTime(2026, 12, 21),
  );

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = FirestoreFoodRepository(firestore, 'user-1');
  });

  test("addItem range l'aliment sous users/{uid}/items", () async {
    final result = await repository.addItem(yogurt);

    expect(result, isA<Ok<String>>());
    final snapshot = await firestore
        .collection('users')
        .doc('user-1')
        .collection('items')
        .get();
    expect(snapshot.docs, hasLength(1));
    expect(snapshot.docs.single['name'], 'Yaourt nature');
  });

  test('watchItems renvoie les aliments triés par péremption', () async {
    await repository.addItem(yogurt);
    await repository.addItem(chicken);

    final items = await repository.watchItems().first;

    expect(items.map((item) => item.name), ['Poulet', 'Yaourt nature']);
    expect(items.last.expiryDate, DateTime(2026, 12, 31));
    expect(items.last.expirySource, ExpirySource.scanned);
  });

  test('updateItem modifie un aliment existant', () async {
    final id = (await repository.addItem(yogurt))
        .fold(ok: (id) => id, err: (_) => '');

    await repository.updateItem(yogurt.copyWith(id: id, quantity: 3));

    final item = await repository.watchItem(id).first;
    expect(item?.quantity, 3);
  });

  test('deleteItem supprime, puis updateItem le restaure', () async {
    final id = (await repository.addItem(yogurt))
        .fold(ok: (id) => id, err: (_) => '');

    await repository.deleteItem(id);
    expect(await repository.watchItem(id).first, isNull);

    await repository.updateItem(yogurt.copyWith(id: id));
    expect(await repository.watchItem(id).first, isNotNull);
  });

  test("un utilisateur ne voit pas les aliments d'un autre", () async {
    await repository.addItem(yogurt);
    final otherUser = FirestoreFoodRepository(firestore, 'user-2');

    expect(await otherUser.watchItems().first, isEmpty);
  });

   test('addItems ajoute plusieurs aliments en un seul lot', () async {
    await repository.addItems([yogurt, chicken]);

    expect(await repository.watchItems().first, hasLength(2));
  });
}