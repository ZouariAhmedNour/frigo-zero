import 'dart:async';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/form_view_model.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_button.dart';
import '../../data/food_providers.dart';
import '../../domain/food_category.dart';
import '../../domain/food_item.dart';
import '../viewmodels/food_actions_view_model.dart';
import '../../../scan/presentation/expiry_scanner.dart';
import '../../data/shelf_life_providers.dart';
import '../../domain/shelf_life.dart';

/// Ajout (`itemId == 'new'`) ou modification d'un aliment.
class FoodFormScreen extends ConsumerWidget {
  const FoodFormScreen({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (itemId == Routes.newItemId) {
      return FoodForm(
        initialItem: _newDraft(ref.watch(shelfLifeEstimatorProvider)),
      );
    }
    return switch (ref.watch(foodItemProvider(itemId))) {
      AsyncData(value: final FoodItem item) =>
        FoodForm(key: ValueKey(item.id), initialItem: item),
      AsyncData() => Scaffold(
          appBar: AppBar(),
          body: const EmptyView(
            emoji: '🤷',
            title: 'Aliment introuvable',
            message: 'Il a peut-être été supprimé.',
          ),
        ),
      AsyncError(:final error) => Scaffold(
          appBar: AppBar(),
          body: ErrorView(message: failureMessage(error)),
        ),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }

    static FoodItem _newDraft(ShelfLifeEstimator estimator) {
    final today = DateUtils.dateOnly(DateTime.now());
    const category = FoodCategory.other;
    return FoodItem(
      name: '',
      category: category,
      purchaseDate: today,
      expiryDate: estimator.estimate(category, today),
      expirySource: ExpirySource.estimated,
    );
  }
}

class FoodForm extends ConsumerStatefulWidget {
  const FoodForm({super.key, required this.initialItem});

  final FoodItem initialItem;

  @override
  ConsumerState<FoodForm> createState() => _FoodFormState();
}

class _FoodFormState extends ConsumerState<FoodForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late FoodCategory _category;
  late int _quantity;
  late DateTime _purchaseDate;
  late DateTime _expiryDate;
  late ExpirySource _expirySource;
  DateTime? _openedAt;

  bool get _isNew => widget.initialItem.isNew;

  ShelfLifeEstimator get _estimator => ref.read(shelfLifeEstimatorProvider);

  @override
  void initState() {
    super.initState();
    final item = widget.initialItem;
    _nameController = TextEditingController(text: item.name);
    _category = item.category;
    _quantity = item.quantity;
    _purchaseDate = item.purchaseDate;
    _expiryDate = item.expiryDate;
    _expirySource = item.expirySource;
    _openedAt = item.openedAt;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _onCategoryChanged(FoodCategory? category) {
    if (category == null) return;
    setState(() {
      _category = category;
      // Tant que la date est estimée, elle suit la catégorie.
      if (_expirySource == ExpirySource.estimated) {
        _expiryDate = _estimator.estimate(category, _purchaseDate);
      }
    });
  }

  Future<DateTime?> _pickDate(DateTime initial) => showDatePicker(
        context: context,
        initialDate: initial,
        firstDate: DateTime(2020),
        lastDate: DateTime(2035),
      );

  Future<void> _pickPurchaseDate() async {
    final picked = await _pickDate(_purchaseDate);
    if (picked == null) return;
    setState(() {
      _purchaseDate = picked;
      if (_expirySource == ExpirySource.estimated) {
        _expiryDate = _estimator.estimate(_category, picked);
      }
    });
  }

  Future<void> _pickExpiryDate() async {
    final picked = await _pickDate(_expiryDate);
    if (picked == null) return;
    setState(() {
      _expiryDate = picked;
      _expirySource = ExpirySource.manual; // l'utilisateur confirme la date
    });
  }

    Future<void> _scanExpiry() async {
    final date = await scanExpiryDate(context, ref);
    if (date == null || !mounted) return;
    setState(() {
      _expiryDate = date;
      _expirySource = ExpirySource.scanned;
    });
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (_expiryDate.isBefore(_purchaseDate)) {
      context.showErrorSnackBar(
        "La date de péremption ne peut pas précéder la date d'achat.",
      );
      return;
    }

    final item = widget.initialItem.copyWith(
      name: _nameController.text.trim(),
      category: _category,
      quantity: _quantity,
      purchaseDate: _purchaseDate,
      expiryDate: _expiryDate,
      expirySource: _expirySource,
      openedAt: _openedAt,
      clearOpenedAt: _openedAt == null,
    );

    final saved = await ref
        .read(foodActionsViewModelProvider.notifier)
        .save(item, previous: _isNew ? null : widget.initialItem);
    if (!saved || !mounted) return;

    context.showSuccessSnackBar(
      _isNew ? 'Aliment ajouté au frigo.' : 'Modifications enregistrées.',
    );
    context.pop();
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer cet aliment ?'),
        content: Text('« ${widget.initialItem.name} » sera retiré du frigo.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false) || !mounted) return;

    // On quitte l'écran d'abord : sinon le flux temps réel signalerait
    // « aliment introuvable » pendant la suppression.
    final actions = ref.read(foodActionsViewModelProvider.notifier);
    context.showSuccessSnackBar('« ${widget.initialItem.name} » supprimé.');
    context.pop();
    unawaited(actions.delete(widget.initialItem.id));
  }

  @override
  Widget build(BuildContext context) {
    ref.listenForErrors(foodActionsViewModelProvider, context);
    final isSaving = ref.watch(foodActionsViewModelProvider).isLoading;
    final theme = Theme.of(context);
    final estimator = ref.watch(shelfLifeEstimatorProvider);
    // Les durées apprises arrivent après l'ouverture : on met à jour
    // la date d'un nouvel aliment tant qu'elle est encore estimée.
    ref.listen(shelfLifeEstimatorProvider, (_, next) {
      if (_isNew && _expirySource == ExpirySource.estimated) {
        setState(() => _expiryDate = next.estimate(_category, _purchaseDate));
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? 'Nouvel aliment' : 'Modifier'),
        actions: [
          if (!_isNew)
            IconButton(
              tooltip: 'Supprimer',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: isSaving ? null : _delete,
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: Text(
                  _category.emoji,
                  style: const TextStyle(fontSize: 64),
                ).animate(key: ValueKey(_category)).scale(
                      begin: const Offset(0.6, 0.6),
                      duration: 300.ms,
                      curve: Curves.easeOutBack,
                    ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.sentences,
                validator: Validators.itemName,
                decoration: const InputDecoration(
                  labelText: 'Nom',
                  hintText: 'ex. Yaourt nature',
                  prefixIcon: Icon(Icons.edit_outlined),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<FoodCategory>(
                initialValue: _category,
                onChanged: _onCategoryChanged,
                decoration: const InputDecoration(labelText: 'Catégorie'),
                items: [
                  for (final category in FoodCategory.values)
                    DropdownMenuItem(
                      value: category,
                      child: Text('${category.emoji}  ${category.label}'),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Text('Quantité', style: theme.textTheme.titleSmall),
                  const Spacer(),
                  IconButton.filledTonal(
                    tooltip: 'Moins',
                    onPressed:
                        _quantity > 1 ? () => setState(() => _quantity--) : null,
                    icon: const Icon(Icons.remove_rounded),
                  ),
                  SizedBox(
                    width: 48,
                    child: Text(
                      '$_quantity',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: 'Plus',
                    onPressed: _quantity < 999
                        ? () => setState(() => _quantity++)
                        : null,
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
              const Divider(height: 32),
              _DateTile(
                icon: Icons.shopping_cart_outlined,
                label: "Date d'achat",
                date: _purchaseDate,
                onTap: _pickPurchaseDate,
              ),
              _DateTile(
                icon: Icons.event_outlined,
                label: 'Date de péremption',
                date: _expiryDate,
                onTap: _pickExpiryDate,
                trailing: _ExpirySourceChip(source: _expirySource),
              ),
                            Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _scanExpiry,
                  icon: const Icon(Icons.document_scanner_outlined),
                  label: const Text('Scanner la date sur l’emballage'),
                ),
              ),
              if (_expirySource == ExpirySource.estimated)
                Padding(
                  padding: const EdgeInsets.only(left: 56, bottom: 8),
                   child: Text(
                    estimator.isLearned(_category)
                        ? 'Estimée d’après tes corrections : '
                            '${estimator.daysFor(_category)} jours pour '
                            '« ${_category.label} ».'
                        : 'Estimée selon la catégorie. Touche la date pour '
                            'saisir celle de l’emballage.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.lock_open_rounded),
                title: const Text('Aliment ouvert'),
                subtitle: Text(
                  _openedAt == null
                      ? 'Pas encore ouvert'
                      : 'Ouvert le ${formatDate(_openedAt!)}',
                ),
                value: _openedAt != null,
                onChanged: (opened) => setState(
                  () => _openedAt =
                      opened ? DateUtils.dateOnly(DateTime.now()) : null,
                ),
              ),
              const SizedBox(height: 24),
              LoadingButton(
                label: _isNew ? 'Ajouter au frigo' : 'Enregistrer',
                icon: Icons.check_rounded,
                isLoading: isSaving,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateTile extends StatelessWidget {
  const _DateTile({
    required this.icon,
    required this.label,
    required this.date,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final DateTime date;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(
        formatDate(date),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      trailing: trailing,
      onTap: onTap,
    );
  }
}

class _ExpirySourceChip extends StatelessWidget {
  const _ExpirySourceChip({required this.source});

  final ExpirySource source;

  @override
  Widget build(BuildContext context) {
    final label = switch (source) {
      ExpirySource.estimated => '≈ Estimée',
      ExpirySource.scanned => '📷 Scannée',
      ExpirySource.manual => '✍️ Saisie',
    };
    return Chip(label: Text(label), visualDensity: VisualDensity.compact);
  }
}