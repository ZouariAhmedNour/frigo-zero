import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/form_view_model.dart';
import '../../data/shelf_life_providers.dart';

final shelfLifeViewModelProvider =
    NotifierProvider.autoDispose<ShelfLifeViewModel, AsyncValue<void>>(
  ShelfLifeViewModel.new,
);

class ShelfLifeViewModel extends FormViewModel {
  Future<bool> reset() => run(() => ref.read(shelfLifeRepositoryProvider).reset());
}