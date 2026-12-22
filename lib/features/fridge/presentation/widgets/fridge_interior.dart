import 'package:material_ui/material_ui.dart';

import '../../../food/domain/food_item.dart';
import '../../domain/fridge_zone.dart';
import 'fridge_painters.dart';
import 'fridge_shelf.dart';

/// Intérieur du frigo : décor en perspective, zones d'aliments, et lumière
/// qui s'allume quand la porte s'ouvre ([light] : 0 fermé → 1 ouvert).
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

  static int _flexOf(FridgeZone zone) => zone == FridgeZone.crisper ? 3 : 2;

  /// Position des étagères, calculée à partir des mêmes « flex » que les
  /// zones : le verre est toujours exactement sous les aliments.
  static List<double> get _shelfFractions {
    final total = FridgeZone.values.map(_flexOf).reduce((a, b) => a + b);
    var accumulated = 0;
    return [
      for (final zone in FridgeZone.values.take(FridgeZone.values.length - 1))
        (accumulated += _flexOf(zone)) / total,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final itemsByZone = {
      for (final zone in FridgeZone.values)
        zone: [
          for (final item in items)
            if (FridgeZone.of(item.category) == zone) item,
        ],
    };

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: FridgeInteriorPainter(shelves: _shelfFractions),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              children: [
                for (final zone in FridgeZone.values)
                  Expanded(
                    flex: _flexOf(zone),
                    child: FridgeShelf(
                      zone: zone,
                      items: itemsByZone[zone]!,
                      onItemTap: onItemTap,
                    ),
                  ),
              ],
            ),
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
                      center: const Alignment(0, -1.05),
                      radius: 1.1,
                      colors: [
                        const Color(0xFFFFF1BD).withValues(
                          alpha: 0.6 * light.value.clamp(0.0, 1.0),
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
    );
  }
}