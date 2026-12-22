import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/form_view_model.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../food/data/food_providers.dart';
import '../../../food/presentation/viewmodels/food_actions_view_model.dart';
import '../widgets/food_quick_sheet.dart';
import '../widgets/fridge_cabinet.dart';

class FridgeScreen extends ConsumerWidget {
  const FridgeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Garde le ViewModel des actions actif et affiche ses erreurs.
    ref.listenForErrors(foodActionsViewModelProvider, context);
    final items = ref.watch(foodItemsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon frigo'),
        actions: [
           IconButton(
            tooltip: 'Scanner un ticket',
            onPressed: () => context.push(Routes.scan),
            icon: const Icon(Icons.document_scanner_outlined),
          ),
          IconButton(
            tooltip: 'Ajouter un aliment',
            onPressed: () => context.push(Routes.newItem),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: switch (items) {
            AsyncData(:final value) => FridgeCabinet(
                items: value,
                onItemTap: (item) => showFoodQuickSheet(context, item),
              ),
            AsyncError(:final error) => ErrorView(
                message: failureMessage(error),
                onRetry: () => ref.invalidate(foodItemsProvider),
              ),
            _ => const Center(child: CircularProgressIndicator()),
          },
        ),
      ),
    );
  }
}