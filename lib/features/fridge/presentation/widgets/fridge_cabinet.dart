import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../food/domain/food_item.dart';
import 'fridge_door.dart';
import 'fridge_interior.dart';
import 'fridge_painters.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';

/// Le frigo complet : caisson 3D, intérieur en perspective, et porte qui
/// pivote sur sa charnière (ressort physique) jusqu'à dépasser l'angle droit.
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
  static const _spring = SpringDescription(
    mass: 1,
    stiffness: 120,
    damping: 15,
  );

  /// Angle d'ouverture maximal ≈ 115° : la porte dépasse l'angle droit
  /// et se range à gauche, sans masquer l'intérieur.
  static const _maxAngle = 2.0;

  /// Proportions de la face avant (largeur / hauteur).
  static const _aspectRatio = 0.6;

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
      SpringSimulation(_spring, _door.value, _isOpen ? 1 : 0, _door.velocity),
    );
  }

  int get _urgentCount => widget.items.where((item) {
        final freshness = item.freshness();
        return freshness == Freshness.urgent || freshness == Freshness.expired;
      }).length;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
            child: LayoutBuilder(
            builder: (context, constraints) {
              // Frigo fermé : il occupe un maximum de place, centré.
              final frontWidth = math.min(
                constraints.maxWidth / 1.2,
                constraints.maxHeight / (1 / _aspectRatio + 0.08),
              );
              final frontHeight = frontWidth / _aspectRatio;
              final depth = Offset(frontWidth * 0.10, -frontWidth * 0.08);
              final front = Rect.fromLTWH(0, -depth.dy, frontWidth, frontHeight);

              // Porte ouverte : elle dépasse d'environ 42 % à gauche.
              // On « recule la caméra » (réduction + glissement) pour tout voir.
              final openScale = math.min(
                1.0,
                constraints.maxWidth / (frontWidth * 1.55),
              );
              final openShift = frontWidth * 0.21 * openScale;

              final fridge = SizedBox(
                width: frontWidth + depth.dx,
                height: frontHeight - depth.dy,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: FridgeBodyPainter(front: front, depth: depth),
                      ),
                    ),
                    Positioned.fromRect(
                      rect: front.deflate(10),
                      child: FridgeInterior(
                        items: widget.items,
                        light: _door,
                        onItemTap: widget.onItemTap,
                      ),
                    ),
                    Positioned.fromRect(
                      rect: front,
                      child: AnimatedBuilder(
                        animation: _door,
                        builder: (context, _) => _buildDoor(),
                      ),
                    ),
                  ],
                ),
              );

              return Center(
                child: AnimatedBuilder(
                  animation: _door,
                  builder: (context, child) {
                    final t = _door.value.clamp(0.0, 1.0);
                    return Transform.translate(
                      offset: Offset(openShift * t, 0),
                      child: Transform.scale(
                        scale: 1 - (1 - openScale) * t,
                        child: child,
                      ),
                    );
                  },
                  child: fridge,
                ),
              );
            },
          ),
        ),  
        const SizedBox(height: 16),
         Row(
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: _toggle,
                icon: Icon(
                  _isOpen ? Icons.door_front_door_rounded : Icons.kitchen_rounded,
                ),
                label: Text(_isOpen ? 'Fermer' : 'Ouvrir le frigo'),
              ),
            ),
            if (_urgentCount > 0) ...[
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => context.push(Routes.recipes),
                  icon: const Icon(Icons.restaurant_rounded),
                  label: const Text('Recettes'),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildDoor() {
    final t = _door.value;
    final angle = -t * _maxAngle;

    // Au-delà de 90°, on voit l'intérieur de la porte. Sa face est vue
    // « de dos » (inversée) : on la retourne de 180° pour la remettre à l'endroit.
    final showInside = angle.abs() > math.pi / 2;
    final face = showInside
        ? Transform(
            alignment: Alignment.center,
            transform: Matrix4.rotationY(math.pi),
            child: const FridgeDoorInside(),
          )
        : FridgeDoor(urgentCount: _urgentCount, onTap: _toggle);

    // La porte est la plus sombre quand elle est perpendiculaire à la lumière.
    final shade = 0.35 * (1 - math.cos(angle).abs());

    return Transform(
      alignment: Alignment.centerLeft, // la charnière
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.0011) // perspective
        ..rotateY(angle),
      child: IgnorePointer(
        ignoring: t > 0.05,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: Colors.black.withValues(alpha: shade),
          ),
          child: face,
        ),
      ),
    );
  }
}