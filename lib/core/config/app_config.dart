/// Configuration publique de l'application.
abstract final class AppConfig {
  /// ID client OAuth « Web » du projet Firebase (public, pas un secret).
  /// Google Sign-In l'utilise pour émettre un idToken accepté par Firebase.
  /// Firebase → Authentication → Sign-in method → Google → Web SDK configuration.
  static const googleServerClientId =
      '506683060530-pu0q6b9ogv6bskgc51i7nbpg6e0a8uht.apps.googleusercontent.com';

   /// Cloudinary : valeurs publiques. La clé secrète (API Secret) ne doit
  /// JAMAIS être dans l'app. Le preset « unsigned » autorise l'envoi sans
  /// secret, avec les restrictions configurées sur Cloudinary.
  static const cloudinaryCloudName = 'jdzx8izq';
  static const cloudinaryUploadPreset = 'frigo_zero_avatars';

  /// Modèle Gemini utilisé via Firebase AI Logic (modifiable sans toucher au code).
  static const geminiModel = 'gemini-3.5-flash-lite';
}