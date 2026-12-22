import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../domain/food_item.dart';

/// Apparence associée à chaque niveau de fraîcheur.
extension FreshnessStyle on Freshness {
  Color get color => switch (this) {
        Freshness.fresh => AppColors.fresh,
        Freshness.soon => AppColors.soon,
        Freshness.urgent => AppColors.urgent,
        Freshness.expired => AppColors.expired,
      };

  String get label => switch (this) {
        Freshness.fresh => 'Frais',
        Freshness.soon => 'Bientôt',
        Freshness.urgent => 'Urgent',
        Freshness.expired => 'Périmé',
      };
}

/// Texte du badge : `J-12` (date confirmée) ou `~J-14` (date estimée).
String expiryLabel(FoodItem item, [DateTime? now]) {
  final days = item.daysLeft(now);
  if (days < 0) return 'Périmé';

  final prefix = item.isEstimated ? '~' : '';
  return days == 0 ? '${prefix}Auj.' : '${prefix}J-$days';}