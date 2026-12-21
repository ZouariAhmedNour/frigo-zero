/// Erreur métier, déjà traduite en message compréhensible pour l'utilisateur.
///
/// Les couches `data` convertissent les exceptions techniques (Firebase,
/// réseau…) en [Failure] : l'interface n'affiche jamais d'erreur brute.
sealed class Failure {
  const Failure(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'Pas de connexion internet. Vérifie ton réseau et réessaie.',
  ]);
}

final class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

final class PermissionFailure extends Failure {
  const PermissionFailure([
    super.message = "Tu n'as pas l'autorisation d'effectuer cette action.",
  ]);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Élément introuvable.']);
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

final class UnknownFailure extends Failure {
  const UnknownFailure([
    super.message = 'Une erreur inattendue est survenue. Réessaie plus tard.',
  ]);
}

/// L'utilisateur a annulé l'action (ex. fermé le sélecteur de compte Google).
/// Ce n'est pas une vraie erreur : aucun message n'est affiché.
final class CancelledFailure extends Failure {
  const CancelledFailure([super.message = 'Action annulée.']);
}