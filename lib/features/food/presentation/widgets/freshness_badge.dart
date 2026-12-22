import 'package:material_ui/material_ui.dart';

import '../../domain/food_item.dart';
import '../freshness_style.dart';

/// Badge `J-12` (plein : date confirmée) ou `~J-14` (contour : estimée).
class FreshnessBadge extends StatelessWidget {
  const FreshnessBadge({super.key, required this.item});

  final FoodItem item;

  @override
  Widget build(BuildContext context) {
    final color = item.freshness().color;
    final estimated = item.isEstimated;

    return Tooltip(
      message: estimated ? 'Date estimée' : 'Date confirmée',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: estimated ? Colors.transparent : color.withValues(alpha: 0.15),
          border: Border.all(color: color, width: 1.5),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          expiryLabel(item),
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}