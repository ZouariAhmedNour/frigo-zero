import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

/// Façade de la porte : inox brossé, poignée, logo et post-it.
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
          borderRadius: BorderRadius.circular(28),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFDFEFF), Color(0xFFE3ECF1), Color(0xFFCFDCE3)],
          ),
          border: Border.all(color: const Color(0xFFBFCDD5), width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 20,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            const Positioned(
              top: 20,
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
              right: 16,
              top: 0,
              bottom: 0,
              child: Center(
                child: Container(
                  width: 10,
                  height: 120,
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
              top: 72,
              left: 24,
              child: _StickyNote(urgentCount: urgentCount),
            ),
            Positioned(
              bottom: 24,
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

class _StickyNote extends StatelessWidget {
  const _StickyNote({required this.urgentCount});

  final int urgentCount;

  @override
  Widget build(BuildContext context) {
    final hasUrgent = urgentCount > 0;

    return Transform.rotate(
      angle: -0.06,
      child: Container(
        width: 128,
        padding: const EdgeInsets.all(12),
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