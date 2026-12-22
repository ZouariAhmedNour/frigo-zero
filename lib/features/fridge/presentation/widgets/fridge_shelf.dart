import 'package:material_ui/material_ui.dart';

import '../../../food/domain/food_item.dart';
import '../../domain/fridge_zone.dart';
import 'food_sprite.dart';

/// Une zone du frigo : étiquette + aliments défilant horizontalement,
/// posés sur une étagère en verre (ou dans le bac à légumes).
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
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
          child: Text(
            zone.label.toUpperCase(),
            style: const TextStyle(
              fontSize: 10,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w700,
              color: Color(0xFF7A8C96),
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (context, index) => Center(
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
      ],
    );

    if (zone == FridgeZone.crisper) {
      return Container(
        margin: const EdgeInsets.fromLTRB(6, 4, 6, 6),
        decoration: BoxDecoration(
          color: const Color(0x3389C9A8),
          border: Border.all(color: const Color(0x5589C9A8), width: 2),
          borderRadius: BorderRadius.circular(14),
        ),
        child: content,
      );
    }
    return Column(children: [Expanded(child: content), const _GlassShelf()]);
  }
}

class _GlassShelf extends StatelessWidget {
  const _GlassShelf();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 6,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(3),
        gradient: const LinearGradient(
          colors: [Color(0x66FFFFFF), Color(0xAAB9D3DE), Color(0x66FFFFFF)],
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x22000000), blurRadius: 4, offset: Offset(0, 3)),
        ],
      ),
    );
  }
}