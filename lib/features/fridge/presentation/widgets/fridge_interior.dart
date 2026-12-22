import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../food/domain/food_item.dart';
import '../../domain/fridge_zone.dart';
import 'fridge_shelf.dart';

/// Caisson et intérieur du frigo, avec la lumière qui s'allume
/// quand la porte s'ouvre ([light] : 0 fermé → 1 ouvert).
class FridgeInterior extends StatelessWidget {
  const FridgeInterior({
    super.key,
    required this.items,
    required this.light,
    required this.onItemTap,
  });

  final List<FoodItem> items;
  final Animation<double> light;
  final ValueChanged<FoodItem> onItemTap;

  @override
  Widget build(BuildContext context) {
    final itemsByZone = {
      for (final zone in FridgeZone.values)
        zone: [
          for (final item in items)
            if (FridgeZone.of(item.category) == zone) item,
        ],
    };

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.fridgeBody,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFF7FBFD), Color(0xFFDCE8EE)],
                  ),
                ),
              ),
            ),
            Column(
              children: [
                for (final zone in FridgeZone.values)
                  Expanded(
                    flex: zone == FridgeZone.crisper ? 3 : 2,
                    child: FridgeShelf(
                      zone: zone,
                      items: itemsByZone[zone]!,
                      onItemTap: onItemTap,
                    ),
                  ),
              ],
            ),
            if (items.isEmpty)
              const Center(
                child: Text(
                  'Frigo vide\nAjoute ton premier aliment avec +',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF7A8C96)),
                ),
              ),
            // Lumière chaude qui s'allume en haut du frigo.
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: light,
                  builder: (context, _) => DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0, -1.1),
                        radius: 1.2,
                        colors: [
                          const Color(0xFFFFF3C4).withValues(
                            alpha: 0.55 * light.value.clamp(0.0, 1.0),
                          ),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}