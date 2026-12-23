import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../food/data/food_providers.dart';
import '../../../food/domain/food_category.dart';
import '../../data/scan_providers.dart';
import '../../domain/scanned_item.dart';
import '../../../food/data/shelf_life_providers.dart';

enum ScanStep { idle, reading, analyzing, review, saving }

/// Un article proposé, coché ou non par l'utilisateur.
class ReviewItem {
  const ReviewItem({required this.scanned, required this.selected});

  final ScannedItem scanned;
  final bool selected;

  ReviewItem copyWith({ScannedItem? scanned, bool? selected}) => ReviewItem(
        scanned: scanned ?? this.scanned,
        selected: selected ?? this.selected,
      );
}

class ScanState {
  const ScanState({
    this.step = ScanStep.idle,
    this.items = const [],
    this.purchaseDate,
    this.usedAi = true,
    this.failure,
  });

  final ScanStep step;
  final List<ReviewItem> items;
  final DateTime? purchaseDate;
  final bool usedAi;

  /// Dernière erreur à afficher (remise à `null` à chaque changement d'état).
  final Failure? failure;

  int get selectedCount => items.where((item) => item.selected).length;

  ScanState copyWith({
    ScanStep? step,
    List<ReviewItem>? items,
    Failure? failure,
  }) =>
      ScanState(
        step: step ?? this.step,
        items: items ?? this.items,
        purchaseDate: purchaseDate,
        usedAi: usedAi,
        failure: failure,
      );
}

final scanViewModelProvider =
    NotifierProvider.autoDispose<ScanViewModel, ScanState>(ScanViewModel.new);

class ScanViewModel extends Notifier<ScanState> {
  @override
  ScanState build() => const ScanState();

  /// Photo → OCR → analyse → liste à valider.
  Future<void> scan(String imagePath) async {
    state = const ScanState(step: ScanStep.reading);

    final ocr = await ref.read(textRecognizerServiceProvider).recognize(imagePath);
    if (!ref.mounted) return;
    final String text;
    switch (ocr) {
      case Ok(:final value):
        text = value;
      case Err(:final failure):
        state = ScanState(failure: failure);
        return;
    }

    state = state.copyWith(step: ScanStep.analyzing);
    final parsed = await ref.read(receiptParserProvider).parse(text);
    if (!ref.mounted) return;

    switch (parsed) {
      case Err(:final failure):
        state = ScanState(failure: failure);
      case Ok(:final value) when value.items.isEmpty:
        state = const ScanState(
          failure: ValidationFailure('Aucun article reconnu sur ce ticket.'),
        );
      case Ok(:final value):
        state = ScanState(
          step: ScanStep.review,
          purchaseDate: value.purchaseDate,
          usedAi: value.usedAi,
            items: [
            for (final item in value.items)
              ReviewItem(
                // Sans IA, les durées viennent de la catégorie :
                // on utilise plutôt celles apprises.
                scanned: value.usedAi
                    ? item
                    : item.copyWith(
                        shelfLifeDays: ref
                            .read(shelfLifeEstimatorProvider)
                            .daysFor(item.category),
                      ),
                selected: item.isFood,
              ),
          ],
        );
    }
  }

  void toggle(int index) => _updateItem(
        index,
        (item) => item.copyWith(selected: !item.selected),
      );

  void changeCategory(int index, FoodCategory category) => _updateItem(
        index,
        (item) => item.copyWith(
          scanned: item.scanned.copyWith(
            category: category,
            shelfLifeDays: category.defaultShelfLifeDays,
          ),
        ),
      );

  /// Enregistre les articles cochés. Renvoie le nombre d'aliments ajoutés.
  Future<int> save() async {
    final now = DateTime.now();
    final purchaseDate =
        state.purchaseDate ?? DateTime(now.year, now.month, now.day);
    final foods = [
      for (final item in state.items)
        if (item.selected) item.scanned.toFoodItem(purchaseDate),
    ];
    if (foods.isEmpty) {
      state = state.copyWith(
        failure: const ValidationFailure('Coche au moins un aliment.'),
      );
      return 0;
    }

    state = state.copyWith(step: ScanStep.saving);
    final result = await ref.read(foodRepositoryProvider).addItems(foods);
    if (!ref.mounted) return result.isOk ? foods.length : 0;

    return result.fold(
      ok: (_) => foods.length,
      err: (failure) {
        state = state.copyWith(step: ScanStep.review, failure: failure);
        return 0;
      },
    );
  }

  void reset() => state = const ScanState();

  void _updateItem(int index, ReviewItem Function(ReviewItem) update) {
    final items = [...state.items];
    items[index] = update(items[index]);
    state = state.copyWith(items: items);
  }
}