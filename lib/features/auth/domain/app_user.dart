/// Utilisateur de l'application, indépendant de Firebase.
///
/// Les couches `domain` et `presentation` manipulent cette classe, jamais
/// le `User` de Firebase : on pourrait changer de fournisseur sans les toucher.
class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.emailVerified = false,
  });

  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final bool emailVerified;
}