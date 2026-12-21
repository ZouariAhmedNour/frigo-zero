import '../../../core/error/result.dart';
import 'app_user.dart';

/// Contrat d'authentification. La couche presentation ne connaît que cette
/// interface ; l'implémentation Firebase vit dans la couche data.
abstract interface class AuthRepository {
  /// Émet l'utilisateur connecté (ou `null`) à chaque changement.
  Stream<AppUser?> authStateChanges();

  AppUser? get currentUser;

  Future<Result<void>> signUp({
    required String displayName,
    required String email,
    required String password,
  });

  Future<Result<void>> signIn({
    required String email,
    required String password,
  });

  /// Connexion avec un compte Google (crée le compte s'il n'existe pas).
  Future<Result<void>> signInWithGoogle();

  Future<Result<void>> sendPasswordResetEmail(String email);

  Future<Result<void>> sendEmailVerification();

  /// Recharge l'utilisateur depuis le serveur et indique si son email
  /// est maintenant vérifié.
  Future<Result<bool>> reloadAndCheckEmailVerified();

  Future<void> signOut();
}