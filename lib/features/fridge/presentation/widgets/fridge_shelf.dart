import 'package:material_ui/material_ui.dart';

import '../../../food/domain/food_item.dart';
import '../../domain/fridge_zone.dart';
import 'food_sprite.dart';

/// Une zone du frigo : étiquette + aliments posés sur l'étagère
/// (ou rangés dans le bac à légumes). Le verre est dessiné par le painter.
class FridgeShelf extends StatelessWidget {
  const FridgeShelf({
    super.key,
    required this.zone,
    required this.items,
    required this.onItemTap,
  });

  final FridgeZone zone;
  final List<FoodItem> items;
  final ValueChanged<FoodItem> onItemTap;

  @override
  Widget build(BuildContext context) {
    final isCrisper = zone == FridgeZone.crisper;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
          child: Text(
            zone.label.toUpperCase(),
            style: const TextStyle(
              fontSize: 9,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w700,
              color: Color(0xFF7A8C96),
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 4),
            // Aliments posés sur l'étagère, en bas de leur zone.
            itemBuilder: (context, index) => Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.only(bottom: isCrisper ? 8 : 6),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: FoodSprite(
                    item: items[index],
                    onTap: () => onItemTap(items[index]),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );

    if (!isCrisper) return content;

    // Bac à légumes : tiroir en plastique translucide.
    return Container(
      margin: const EdgeInsets.fromLTRB(4, 8, 4, 4),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x2689C9A8), Color(0x5589C9A8)],
        ),
        border: Border.all(color: const Color(0x7789C9A8), width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: content,
    );
  }
}