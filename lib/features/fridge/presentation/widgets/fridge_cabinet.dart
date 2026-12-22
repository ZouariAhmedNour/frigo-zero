import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../food/domain/food_item.dart';
import 'fridge_door.dart';
import 'fridge_interior.dart';

/// Le frigo complet : intérieur + porte qui pivote en 3D sur sa charnière,
/// animée par un ressort physique.
class FridgeCabinet extends StatefulWidget {
  const FridgeCabinet({
    super.key,
    required this.items,
    required this.onItemTap,
  });

  final List<FoodItem> items;
  final ValueChanged<FoodItem> onItemTap;

  @override
  State<FridgeCabinet> createState() => _FridgeCabinetState();
}

class _FridgeCabinetState extends State<FridgeCabinet>
    with SingleTickerProviderStateMixin {
  /// Ressort : raideur (vitesse d'ouverture) et amortissement (rebond).
  static const _spring = SpringDescription(
    mass: 1,
    stiffness: 140,
    damping: 14,
  );

  /// Angle maximal d'ouverture (≈ 83°).
  static const _maxAngle = 1.45;

  /// 0 = porte fermée, 1 = ouverte. « unbounded » : le ressort peut
  /// légèrement dépasser 1 pour un rebond naturel.
  late final AnimationController _door = AnimationController.unbounded(
    vsync: this,
  );

  bool _isOpen = false;

  @override
  void dispose() {
    _door.dispose();
    super.dispose();
  }

  void _toggle() {
    HapticFeedback.mediumImpact();
    setState(() => _isOpen = !_isOpen);
    _door.animateWith(
      SpringSimulation(
        _spring,
        _door.value,
        _isOpen ? 1 : 0,
        _door.velocity,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final urgentCount = widget.items.where((item) {
      final freshness = item.freshness();
      return freshness == Freshness.urgent || freshness == Freshness.expired;
    }).length;

    return Column(
      children: [
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 0.62,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: FridgeInterior(
                      items: widget.items,
                      light: _door,
                      onItemTap: widget.onItemTap,
                    ),
                  ),
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _door,
                      builder: (context, door) {
                        final t = _door.value;
                        return Transform(
                          alignment: Alignment.centerLeft, // la charnière
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.0012) // perspective
                            ..rotateY(-t * _maxAngle),
                          child: IgnorePointer(
                            ignoring: t > 0.05,
                            child: DecoratedBox(
                              position: DecorationPosition.foreground,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(28),
                                // La porte s'assombrit en tournant.
                                color: Colors.black.withValues(
                                  alpha: (t * 0.25).clamp(0.0, 0.25),
                                ),
                              ),
                              child: door,
                            ),
                          ),
                        );
                      },
                      child: FridgeDoor(
                        urgentCount: urgentCount,
                        onTap: _toggle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.tonalIcon(
          onPressed: _toggle,
          icon: Icon(
            _isOpen ? Icons.door_front_door_rounded : Icons.kitchen_rounded,
          ),
          label: Text(_isOpen ? 'Fermer le frigo' : 'Ouvrir le frigo'),
        ),
      ],
    );
  }
}