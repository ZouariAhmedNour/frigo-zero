import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

/// Face extérieure de la porte : inox brossé, poignée, logo et post-it.
class FridgeDoor extends StatelessWidget {
  const FridgeDoor({super.key, required this.urgentCount, required this.onTap});

  final int urgentCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFDFEFF), Color(0xFFE3ECF1), Color(0xFFCFDCE3)],
          ),
          border: Border.all(color: const Color(0xFFBFCDD5), width: 1.5),
        ),
        child: Stack(
          children: [
            const Positioned(
              top: 18,
              left: 0,
              right: 0,
              child: Text(
                'FRIGO ZÉRO',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF8FA3AE),
                  fontWeight: FontWeight.w800,
                  letterSpacing: 3,
                ),
              ),
            ),
            Positioned(
              right: 14,
              top: 0,
              bottom: 0,
              child: Center(
                child: Container(
                  width: 10,
                  height: 110,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFB8C5CC),
                        Color(0xFFEFF4F6),
                        Color(0xFFA9B7BF),
                      ],
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 6,
                        offset: Offset(2, 2),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 64,
              left: 20,
              child: _StickyNote(urgentCount: urgentCount),
            ),
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: const Text(
                'Touche pour ouvrir',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF8FA3AE)),
              )
                  .animate(onPlay: (controller) => controller.repeat(reverse: true))
                  .fadeIn(duration: 1200.ms),
            ),
          ],
        ),
      ),
    );
  }
}

/// Face intérieure de la porte, visible quand elle est ouverte :
/// boîte à œufs et balconnets.
class FridgeDoorInside extends StatelessWidget {
  const FridgeDoorInside({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: const Color(0xFFE6EDF1),
        border: Border.all(color: const Color(0xFFC9D6DD), width: 6),
      ),
      child: const Column(
        children: [
          _EggTray(),
          Spacer(),
          _DoorBin(),
          Spacer(),
          _DoorBin(),
          Spacer(),
          _DoorBin(height: 56),
        ],
      ),
    );
  }
}

class _DoorBin extends StatelessWidget {
  const _DoorBin({this.height = 40});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x55FFFFFF), Color(0xAAD5E3EA)],
        ),
        border: const Border(
          top: BorderSide(color: Color(0xEEFFFFFF), width: 3),
        ),
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }
}

class _EggTray extends StatelessWidget {
  const _EggTray();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0x66FFFFFF),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (var i = 0; i < 4; i++)
            Container(
              width: 14,
              height: 18,
              decoration: BoxDecoration(
                color: const Color(0xFFD9E3E8),
                borderRadius: BorderRadius.circular(9),
              ),
            ),
        ],
      ),
    );
  }
}

class _StickyNote extends StatelessWidget {
  const _StickyNote({required this.urgentCount});

  final int urgentCount;

  @override
  Widget build(BuildContext context) {
    final hasUrgent = urgentCount > 0;

    return Transform.rotate(
      angle: -0.06,
      child: Container(
        width: 118,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: hasUrgent ? const Color(0xFFFFE07A) : const Color(0xFFCFF5D8),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 6,
              offset: Offset(2, 4),
            ),
          ],
        ),
        child: Text(
          hasUrgent ? '⚠️ $urgentCount à consommer vite !' : '✨ Tout est frais',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: Color(0xFF3A3A3A),
          ),
        ),
      ),
    );
  }
}