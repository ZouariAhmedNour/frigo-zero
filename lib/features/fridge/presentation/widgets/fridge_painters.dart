import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Caisson du frigo en projection oblique : face avant, dessus et côté
/// droit, plus une ombre au sol.
class FridgeBodyPainter extends CustomPainter {
  const FridgeBodyPainter({required this.front, required this.depth});

  /// Rectangle de la face avant.
  final Rect front;

  /// Décalage qui simule la profondeur (vers la droite et vers le haut).
  final Offset depth;

  @override
  void paint(Canvas canvas, Size size) {
    // Ombre au sol, sous le frigo.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(front.center.dx + depth.dx / 2, front.bottom + 4),
        width: front.width * 1.1,
        height: 24,
      ),
      Paint()
        ..color = const Color(0x40000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );

    final back = front.shift(depth);

    // Dessus : éclairé par la lumière de la pièce.
    _fillPath(
      canvas,
      Path()
        ..moveTo(front.left + 8, front.top)
        ..lineTo(back.left + 8, back.top)
        ..lineTo(back.right, back.top)
        ..lineTo(front.right, front.top)
        ..close(),
      const LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [Color(0xFFF2F6F8), Color(0xFFDCE5EA)],
      ),
    );

    // Côté droit : dans l'ombre.
    _fillPath(
      canvas,
      Path()
        ..moveTo(front.right, front.top)
        ..lineTo(back.right, back.top)
        ..lineTo(back.right, back.bottom - 8)
        ..lineTo(front.right, front.bottom)
        ..close(),
      const LinearGradient(colors: [Color(0xFFB9C7CF), Color(0xFF8FA2AD)]),
    );

    // Cadre de la face avant (visible autour de l'intérieur).
    final frame = RRect.fromRectAndRadius(front, const Radius.circular(18));
    canvas.drawRRect(frame, Paint()..color = AppColors.fridgeBody);
    canvas.drawRRect(
      frame,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0xFFBFCDD5),
    );
  }

  static void _fillPath(Canvas canvas, Path path, Gradient gradient) =>
      canvas.drawPath(
        path,
        Paint()..shader = gradient.createShader(path.getBounds()),
      );

  @override
  bool shouldRepaint(FridgeBodyPainter oldDelegate) =>
      oldDelegate.front != front || oldDelegate.depth != depth;
}

/// Intérieur du frigo en perspective centrale : plafond, plancher, parois
/// latérales, mur du fond et étagères en verre vues en profondeur.
class FridgeInteriorPainter extends CustomPainter {
  const FridgeInteriorPainter({required this.shelves});

  /// Hauteur de chaque étagère, en fraction de la hauteur (0 → 1).
  final List<double> shelves;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = Offset.zero & size;
    // Le mur du fond est plus petit : il est plus loin.
    final back = Rect.fromLTRB(
      size.width * 0.12,
      size.height * 0.06,
      size.width * 0.88,
      size.height * 0.94,
    );

    // Plafond, plancher, paroi gauche, paroi droite.
    _quad(
      canvas,
      [outer.topLeft, outer.topRight, back.topRight, back.topLeft],
      const [Color(0xFFD5E1E7), Color(0xFFEAF1F4)],
      vertical: true,
    );
    _quad(
      canvas,
      [back.bottomLeft, back.bottomRight, outer.bottomRight, outer.bottomLeft],
      const [Color(0xFFE4ECF0), Color(0xFFCCDAE1)],
      vertical: true,
    );
    _quad(
      canvas,
      [outer.topLeft, back.topLeft, back.bottomLeft, outer.bottomLeft],
      const [Color(0xFFCAD8DF), Color(0xFFE2EBEF)],
    );
    _quad(
      canvas,
      [back.topRight, outer.topRight, outer.bottomRight, back.bottomRight],
      const [Color(0xFFE2EBEF), Color(0xFFC4D3DA)],
    );

    // Mur du fond.
    canvas.drawRect(
      back,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF9FCFD), Color(0xFFE4EDF1)],
        ).createShader(back),
    );

    // Étagères : un plan de verre entre le bord avant et le mur du fond.
    for (final fraction in shelves) {
      final yFront = size.height * fraction;
      final yBack = back.top + fraction * back.height;

      canvas.drawPath(
        Path()
          ..moveTo(0, yFront)
          ..lineTo(size.width, yFront)
          ..lineTo(back.right, yBack)
          ..lineTo(back.left, yBack)
          ..close(),
        Paint()..color = const Color(0x4DB7DDEB),
      );
      // Tranche avant du verre : un reflet clair et une fine ombre.
      canvas.drawLine(
        Offset(0, yFront),
        Offset(size.width, yFront),
        Paint()
          ..color = const Color(0xE6FFFFFF)
          ..strokeWidth = 3,
      );
      canvas.drawLine(
        Offset(0, yFront + 2.5),
        Offset(size.width, yFront + 2.5),
        Paint()
          ..color = const Color(0x26000000)
          ..strokeWidth = 1.5,
      );
    }
  }

  static void _quad(
    Canvas canvas,
    List<Offset> points,
    List<Color> colors, {
    bool vertical = false,
  }) {
    final path = Path()..addPolygon(points, true);
    final gradient = LinearGradient(
      begin: vertical ? Alignment.topCenter : Alignment.centerLeft,
      end: vertical ? Alignment.bottomCenter : Alignment.centerRight,
      colors: colors,
    );
    canvas.drawPath(
      path,
      Paint()..shader = gradient.createShader(path.getBounds()),
    );
  }

  @override
  bool shouldRepaint(FridgeInteriorPainter oldDelegate) => false;
}