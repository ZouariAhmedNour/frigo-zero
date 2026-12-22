
import 'package:material_ui/material_ui.dart';

/// Palette de l'application : vert « frais » + codes couleur de fraîcheur.
abstract final class AppColors {
  static const seed = Color(0xFF1FA67A);

  /// Aliment frais (plus de 5 jours).
  static const fresh = Color(0xFF2E9E5B);

  /// Expire bientôt (3 à 5 jours).
  static const soon = Color(0xFFF4A422);

  /// Urgent (2 jours ou moins) : clignote dans le frigo.
  static const urgent = Color(0xFFE5484D);

  /// Périmé : rouge foncé.
  static const expired = Color(0xFF8E1B2B);
 
  static const fridgeBody = Color(0xFFE9F1F4);
}