import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../food/domain/food_item.dart';
import '../../../food/presentation/food_asset.dart';
import '../../../food/presentation/freshness_style.dart';

/// Un aliment dans le frigo : illustration 3D + badge de péremption.
/// Les aliments urgents ou périmés clignotent en rouge.
class FoodSprite extends StatelessWidget {
  const FoodSprite({super.key, required this.item, this.onTap, this.size = 52});

  final FoodItem item;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final freshness = item.freshness();
    final isUrgent =
        freshness == Freshness.urgent || freshness == Freshness.expired;

    Widget image = Image.asset(
      FoodAsset.resolve(item).path,
      width: size,
      height: size,
      filterQuality: FilterQuality.medium,
    );
    if (isUrgent) {
      image = image
          .animate(onPlay: (controller) => controller.repeat(reverse: true))
          .tint(color: AppColors.urgent, end: 0.55, duration: 700.ms)
          .scaleXY(end: 1.08, duration: 700.ms);
    }

    return Semantics(
      button: true,
      label: '${item.name}, ${expiryLabel(item)}',
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                image,
                if (item.quantity > 1)
                  Positioned(
                    top: -4,
                    right: -8,
                    child: _QuantityChip(quantity: item.quantity),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            _MiniBadge(item: item, color: freshness.color),
          ],
        ),
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  const _MiniBadge({required this.item, required this.color});

  final FoodItem item;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: item.isEstimated ? Colors.white : color.withValues(alpha: 0.18),
        border: Border.all(color: color, width: 1.2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        expiryLabel(item),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

class _QuantityChip extends StatelessWidget {
  const _QuantityChip({required this.quantity});

  final int quantity;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: const Color(0xFF37474F),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '×$quantity',
        style: const TextStyle(
          fontSize: 10,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}