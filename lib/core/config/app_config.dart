/// Configuration publique de l'application.
abstract final class AppConfig {
  /// ID client OAuth « Web » du projet Firebase (public, pas un secret).
  /// Google Sign-In l'utilise pour émettre un idToken accepté par Firebase.
  /// Firebase → Authentication → Sign-in method → Google → Web SDK configuration.
  static const googleServerClientId =
      '506683060530-pu0q6b9ogv6bskgc51i7nbpg6e0a8uht.apps.googleusercontent.com';
}