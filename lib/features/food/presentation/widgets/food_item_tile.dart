import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/date_format.dart';
import '../../domain/food_item.dart';
import '../freshness_style.dart';
import 'freshness_badge.dart';

/// Une ligne de l'inventaire.
class FoodItemTile extends StatelessWidget {
  const FoodItemTile({super.key, required this.item, this.onTap});

  final FoodItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = item.freshness().color;
    final title =
        item.quantity > 1 ? '${item.name} × ${item.quantity}' : item.name;
    final opened = item.isOpened ? 'Ouvert · ' : '';

    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: color.withValues(alpha: 0.15),
          child: Text(item.category.emoji, style: const TextStyle(fontSize: 24)),
        ),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          '${item.category.label} · ${opened}exp. ${formatDate(item.effectiveExpiryDate)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: FreshnessBadge(item: item),
      ),
    );
  }
}